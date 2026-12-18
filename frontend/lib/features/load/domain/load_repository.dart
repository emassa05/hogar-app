import '../../../core/result/result.dart';
import 'household_event.dart';
import 'load_breakdown.dart';
import 'load_distribution.dart';
import 'load_statistics.dart';

abstract interface class LoadRepository {
  Future<Result<LoadDistribution>> distribution(
    String householdId, {
    required LoadPeriod period,
    required DateTime date,
  });
  Future<Result<MemberLoadBreakdown>> memberBreakdown(
    String householdId,
    String userId, {
    required LoadPeriod period,
    required DateTime date,
  });
  Future<Result<LoadStatistics>> statistics(
    String householdId, {
    required DateTime from,
    required DateTime to,
  });
  Future<Result<HouseholdEventPage>> history(
    String householdId, {
    required DateTime from,
    required DateTime to,
    String? userId,
    ActivityKind? kind,
    String? cursor,
  });
}
