import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../data/dashboard_repository_impl.dart';
import '../domain/dashboard_entities.dart';
part 'dashboard_providers.g.dart';

@riverpod
Future<Dashboard?> dashboard(Ref ref) async {
  final householdId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.activeHouseholdId),
  );
  if (householdId == null) return null;
  return (await ref.read(dashboardRepositoryProvider).load(householdId))
      .valueOrThrow;
}

extension DashboardSections on Dashboard {
  List<DashboardTask> get _pendingToday => [
    for (final task in today)
      if (task.status != TaskStatus.completed) task,
  ]..sort(_byTime);

  DashboardTask? get currentTask {
    final pending = _pendingToday;
    return pending.isEmpty ? null : pending.first;
  }

  List<DashboardTask> get restOfToday {
    final current = currentTask;
    return [
      for (final task in today)
        if (task.id != current?.id) task,
    ]..sort(_byTime);
  }

  static int _byTime(DashboardTask a, DashboardTask b) {
    if (a.dueTime == b.dueTime) return 0;
    if (a.dueTime == null) return 1;
    if (b.dueTime == null) return -1;
    return a.dueTime!.compareTo(b.dueTime!);
  }
}
