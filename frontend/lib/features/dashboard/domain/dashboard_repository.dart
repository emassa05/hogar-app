import '../../../core/result/result.dart';
import 'dashboard_entities.dart';

abstract interface class DashboardRepository {
  Future<Result<Dashboard>> load(String householdId);
}
