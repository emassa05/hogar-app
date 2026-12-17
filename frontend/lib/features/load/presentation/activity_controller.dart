import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/result/result.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../data/load_repository_impl.dart';
import '../domain/household_event.dart';
import 'load_providers.dart';
part 'activity_controller.freezed.dart';
part 'activity_controller.g.dart';

typedef ActivityQuery = ({String? userId, ActivityKind? kind});

@freezed
class ActivityFeed with _$ActivityFeed {
  const factory ActivityFeed({
    @Default(<HouseholdEvent>[]) List<HouseholdEvent> items,
    String? nextCursor,
    @Default(false) bool loadingMore,
    AppException? error,
  }) = _ActivityFeed;
}

@riverpod
class ActivityFilter extends _$ActivityFilter {
  @override
  ActivityQuery build() => (userId: null, kind: null);

  void selectMember(String? userId) =>
      state = (userId: userId, kind: state.kind);

  void selectKind(ActivityKind? kind) =>
      state = (userId: state.userId, kind: kind);
}

@riverpod
class HouseholdActivity extends _$HouseholdActivity {
  int _generation = 0;
  Future<Result<HouseholdEventPage>> Function(String? cursor)? _fetch;

  @override
  Future<ActivityFeed> build() async {
    final generation = ++_generation;
    ref.onDispose(() => _generation++);
    final householdId = ref.watch(
      sessionControllerProvider.select(
        (value) => value.user?.activeHouseholdId,
      ),
    );
    final filter = ref.watch(activityFilterProvider);
    final now = DateTime.now();
    final range = historyRange(
      ref.watch(historyPeriodProvider),
      DateTime(now.year, now.month, now.day),
    );
    if (householdId == null) return const ActivityFeed();
    final repository = ref.read(loadRepositoryProvider);
    final fetch = _fetch = (cursor) => repository.history(
      householdId,
      from: range.from,
      to: range.to,
      userId: filter.userId,
      kind: filter.kind,
      cursor: cursor,
    );
    final page = (await fetch(null)).valueOrThrow;
    if (generation != _generation) return const ActivityFeed();
    return ActivityFeed(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final feed = state.valueOrNull;
    final fetch = _fetch;
    if (feed == null ||
        fetch == null ||
        feed.loadingMore ||
        feed.nextCursor == null) {
      return;
    }
    final generation = _generation;
    state = AsyncData(feed.copyWith(loadingMore: true, error: null));
    final result = await fetch(feed.nextCursor);
    final current = state.valueOrNull;
    if (generation != _generation || current == null) return;
    state = AsyncData(switch (result) {
      Success(:final value) => current.copyWith(
        items: [...current.items, ...value.items],
        nextCursor: value.nextCursor,
        loadingMore: false,
      ),
      Failure(:final error) => current.copyWith(
        loadingMore: false,
        error: error,
      ),
    });
  }
}
