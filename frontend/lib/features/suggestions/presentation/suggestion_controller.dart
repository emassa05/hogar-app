import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/request_options.dart';
import '../../../core/result/result.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../households/domain/household_entities.dart';
import '../../load/presentation/load_providers.dart';
import '../data/suggestion_repository_impl.dart';
import '../domain/suggestion_entities.dart';
part 'suggestion_controller.freezed.dart';
part 'suggestion_controller.g.dart';

enum SuggestionAction { accept, decline, approve, dismiss }

@freezed
class SuggestionBoard with _$SuggestionBoard {
  const SuggestionBoard._();
  const factory SuggestionBoard({
    @Default([]) List<Suggestion> items,
    @Default(GenerationStatus.active) GenerationStatus generationStatus,
    @Default(false) bool isAdmin,
    @Default('') String userId,
    String? busyId,
    AppException? error,
  }) = _SuggestionBoard;

  List<SuggestionAction> actionsFor(Suggestion suggestion) {
    if (!suggestion.isOpen) return const [];
    final mine =
        suggestion.status == SuggestionStatus.pendingAgreement &&
        suggestion.decisionOf(userId) == AgreementDecision.pending;
    return [
      if (mine) ...[SuggestionAction.accept, SuggestionAction.decline],
      if (isAdmin && suggestion.status == SuggestionStatus.pendingApproval)
        SuggestionAction.approve,
      if (isAdmin) SuggestionAction.dismiss,
    ];
  }

  Suggestion? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

@riverpod
class SuggestionController extends _$SuggestionController {
  final _approvals = <String, IdempotentAction>{};
  String? _householdId;

  @override
  Future<SuggestionBoard?> build() async {
    final user = ref.watch(sessionControllerProvider.select((v) => v.user));
    final householdId = user?.activeHouseholdId;
    _householdId = householdId;
    if (user == null || householdId == null) return null;
    final page =
        (await ref
                .read(suggestionRepositoryProvider)
                .list(
                  householdId,
                  statuses: const [
                    SuggestionStatus.pendingAgreement,
                    SuggestionStatus.pendingApproval,
                  ],
                ))
            .valueOrThrow;
    final dashboard = await ref.read(dashboardProvider.future);
    return SuggestionBoard(
      items: page.items,
      generationStatus: page.generationStatus,
      isAdmin: dashboard?.household.myRole == MemberRole.admin,
      userId: user.id,
    );
  }

  Future<bool> perform(Suggestion suggestion, SuggestionAction action) async {
    final board = state.valueOrNull;
    final householdId = _householdId;
    if (board == null || householdId == null || board.busyId != null) {
      return false;
    }
    state = AsyncData(board.copyWith(busyId: suggestion.id, error: null));
    final repository = ref.read(suggestionRepositoryProvider);
    final result = await switch (action) {
      SuggestionAction.accept => repository.respond(
        householdId,
        suggestion.id,
        accept: true,
      ),
      SuggestionAction.decline => repository.respond(
        householdId,
        suggestion.id,
        accept: false,
      ),
      SuggestionAction.approve => repository.approve(
        householdId,
        suggestion.id,
        _approvals.putIfAbsent(suggestion.id, IdempotentAction.new).key,
      ),
      SuggestionAction.dismiss => repository.dismiss(
        householdId,
        suggestion.id,
      ),
    };
    final current = state.valueOrNull;
    if (current == null) return false;
    switch (result) {
      case Success(:final value):
        _approvals.remove(suggestion.id);
        state = AsyncData(
          current.copyWith(
            busyId: null,
            items: [
              for (final item in current.items)
                if (item.id != value.id) item else if (value.isOpen) value,
            ],
          ),
        );
        if (value.status == SuggestionStatus.approved) {
          ref.invalidate(householdLoadProvider);
          ref.invalidate(dashboardProvider);
        }
        if (!value.isOpen) ref.invalidateSelf();
        return true;
      case Failure(:final error):
        state = AsyncData(current.copyWith(busyId: null, error: error));
        return false;
    }
  }
}
