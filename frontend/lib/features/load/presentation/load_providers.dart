import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../data/load_repository_impl.dart';
import '../domain/load_distribution.dart';
part 'load_providers.g.dart';

typedef LoadQuery = ({LoadPeriod period, DateTime date});

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

@riverpod
class LoadSelection extends _$LoadSelection {
  @override
  LoadQuery build() => (period: LoadPeriod.week, date: _today());

  void select(LoadPeriod period) => state = (period: period, date: _today());

  void shift(int steps) {
    final date = state.date;
    state = (
      period: state.period,
      date: switch (state.period) {
        LoadPeriod.week => DateTime(
          date.year,
          date.month,
          date.day + 7 * steps,
        ),
        LoadPeriod.month => DateTime(date.year, date.month + steps),
      },
    );
  }
}

@riverpod
Future<LoadDistribution?> householdLoad(
  Ref ref,
  LoadPeriod period,
  DateTime date,
) async {
  final householdId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.activeHouseholdId),
  );
  if (householdId == null) return null;
  return (await ref
          .read(loadRepositoryProvider)
          .distribution(householdId, period: period, date: date))
      .valueOrThrow;
}

@riverpod
Future<LoadDistribution?> selectedLoad(Ref ref) {
  final query = ref.watch(loadSelectionProvider);
  return ref.watch(householdLoadProvider(query.period, query.date).future);
}

@riverpod
Future<LoadDistribution?> currentWeekLoad(Ref ref) =>
    ref.watch(householdLoadProvider(LoadPeriod.week, _today()).future);
