import '../../../core/result/result.dart';
import 'load_distribution.dart';

abstract interface class LoadRepository {
  Future<Result<LoadDistribution>> distribution(
    String householdId, {
    required LoadPeriod period,
    required DateTime date,
  });
}
