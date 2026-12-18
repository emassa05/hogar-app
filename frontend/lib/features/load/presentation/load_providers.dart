import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../data/load_repository_impl.dart';
import '../domain/load_breakdown.dart';
import '../domain/load_distribution.dart';
import '../domain/load_statistics.dart';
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
Future<MemberLoadBreakdown?> memberLoadBreakdown(Ref ref, String userId) async {
  final householdId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.activeHouseholdId),
  );
  if (householdId == null) return null;
  final query = ref.watch(loadSelectionProvider);
  return (await ref
          .read(loadRepositoryProvider)
          .memberBreakdown(
            householdId,
            userId,
            period: query.period,
            date: query.date,
          ))
      .valueOrThrow;
}

@riverpod
Future<LoadDistribution> weeklyLoad(Ref ref, String householdId) async {
  ref.watch(sessionControllerProvider.select((session) => session.user?.id));
  return (await ref
          .watch(loadRepositoryProvider)
          .distribution(householdId, period: LoadPeriod.week, date: _today()))
      .valueOrThrow;
}

@riverpod
Future<LoadDistribution?> currentWeekLoad(Ref ref) =>
    ref.watch(householdLoadProvider(LoadPeriod.week, _today()).future);

typedef HistoryRange = ({DateTime from, DateTime to});

HistoryRange historyRange(LoadPeriod period, DateTime today) =>
    switch (period) {
      LoadPeriod.week => (
        from: DateTime(today.year, today.month, today.day - today.weekday - 48),
        to: DateTime(today.year, today.month, today.day - today.weekday + 7),
      ),
      LoadPeriod.month => (
        from: DateTime(today.year, today.month - 5),
        to: DateTime(today.year, today.month + 1, 0),
      ),
    };

@riverpod
class HistoryPeriod extends _$HistoryPeriod {
  @override
  LoadPeriod build() => LoadPeriod.week;

  void select(LoadPeriod period) => state = period;
}

@riverpod
Future<LoadStatistics?> loadHistory(Ref ref) async {
  final householdId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.activeHouseholdId),
  );
  if (householdId == null) return null;
  final range = historyRange(ref.watch(historyPeriodProvider), _today());
  return (await ref
          .read(loadRepositoryProvider)
          .statistics(householdId, from: range.from, to: range.to))
      .valueOrThrow;
}
