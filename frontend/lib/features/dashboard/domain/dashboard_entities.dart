import 'package:freezed_annotation/freezed_annotation.dart';
import '../../households/domain/household_entities.dart';
import '../../load/domain/load_figures.dart';
import '../../templates/domain/template_entities.dart';
part 'dashboard_entities.freezed.dart';

enum TaskStatus { pending, overdue, completed }

enum TaskKind { individual, shared }

enum TaskOrigin { manual, routine, template, unplanned }

@freezed
class DashboardParticipation with _$DashboardParticipation {
  const factory DashboardParticipation({
    required String id,
    required UserReference? assignee,
    required TaskStatus status,
  }) = _DashboardParticipation;
}

@freezed
class DashboardTask with _$DashboardTask {
  const DashboardTask._();
  const factory DashboardTask({
    required String id,
    required String title,
    required String categoryKey,
    required String categoryName,
    required DateTime dueDate,
    required String? dueTime,
    required int estimatedDurationMinutes,
    required TaskKind kind,
    required TaskStatus status,
    required TaskOrigin origin,
    required List<DashboardParticipation> participations,
  }) = _DashboardTask;
  bool get hasFreeParticipation =>
      participations.any((value) => value.assignee == null);
}

@freezed
class Dashboard with _$Dashboard {
  const Dashboard._();
  const factory Dashboard({
    required HouseholdSummary household,
    required DateTime weekStart,
    required DateTime weekEnd,
    required int? capacityPercent,
    required LoadFigures planned,
    required LoadFigures completed,
    required List<DashboardTask> overdue,
    required List<DashboardTask> today,
    required List<DashboardTask> available,
  }) = _Dashboard;
  bool get isClear => overdue.isEmpty && today.isEmpty && available.isEmpty;
}
