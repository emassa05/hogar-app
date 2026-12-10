import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../domain/task_entities.dart';
import '../../domain/task_repository.dart';
import '../task_controllers.dart';
import '../task_state.dart';
import '../task_strings.dart';
import '../widgets/task_sheets.dart';
import '../widgets/task_widgets.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({required this.householdId, super.key});
  final String householdId;

  Future<void> _openFilters(
    BuildContext context,
    WidgetRef ref,
    TaskListFilters filters,
  ) async {
    final categories = await ref.read(taskCategoriesProvider.future);
    if (!context.mounted) return;
    final choice = await showTaskSheet<TaskFilterChoice>(
      context,
      (_) => TaskFiltersSheet(filters: filters, categories: categories),
    );
    if (choice == null) return;
    ref
        .read(taskListFiltersControllerProvider(householdId).notifier)
        .apply(
          statuses: choice.statuses,
          period: choice.period,
          categoryKey: choice.categoryKey,
        );
  }

  void _open(BuildContext context, HouseholdTask task) => unawaited(
    context.pushNamed(
      RouteNames.taskDetail,
      pathParameters: {'taskId': task.id},
    ),
  );

  Future<void> _take(
    BuildContext context,
    WidgetRef ref,
    HouseholdTask task,
    DateTime today,
  ) async {
    ref.read(taskActionsProvider(householdId).notifier).clearError();
    await showTaskSheet<HouseholdTask>(
      context,
      (_) => TakeTaskSheet(task: task, today: today),
    );
  }

  Future<void> _complete(
    BuildContext context,
    WidgetRef ref,
    HouseholdTask task,
    Participation participation,
  ) async {
    ref.read(taskActionsProvider(householdId).notifier).clearError();
    await showTaskSheet<HouseholdTask>(
      context,
      (_) => CompleteTaskSheet(task: task, participation: participation),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(taskListFiltersControllerProvider(householdId));
    final controller = ref.read(
      taskListFiltersControllerProvider(householdId).notifier,
    );
    final tasks = ref.watch(taskListProvider(householdId));
    final userId = ref.watch(
      sessionControllerProvider.select((value) => value.user?.id),
    );
    final today = TaskDates.dateOnly(DateTime.now());
    return AppScaffold(
      variant: ScaffoldVariant.household,
      header: StepHeader(
        title: TaskStrings.tasks,
        onBack: context.canPop() ? () => context.pop() : null,
      ),
      footer: PrimaryButton(
        label: TaskStrings.newTask,
        trailingIcon: AppIcons.plus,
        onPressed: () => unawaited(context.pushNamed(RouteNames.taskCreate)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedTabs<AssigneeFilter>(
            values: AssigneeFilter.values,
            labels: const [
              TaskStrings.all,
              TaskStrings.mine,
              TaskStrings.available,
            ],
            selected: filters.assignee,
            onSelected: controller.selectAssignee,
          ),
          const SizedBox(height: 12),
          DayStrip(
            selected: filters.selectedDay,
            today: today,
            onSelected: controller.selectDay,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextLinkButton(
              label: filters.isFiltered
                  ? TaskStrings.activeFilters
                  : TaskStrings.filters,
              onPressed: () => _openFilters(context, ref, filters),
            ),
          ),
          AsyncContent<TaskListData>(
            value: tasks,
            onRetry: () => ref.invalidate(taskListProvider(householdId)),
            builder: (data) => data.isEmpty
                ? const _EmptyTasks()
                : _TaskSections(
                    data: data,
                    today: today,
                    userId: userId ?? '',
                    onOpen: (task) => _open(context, task),
                    onTake: (task) => _take(context, ref, task, today),
                    onComplete: (task, participation) =>
                        _complete(context, ref, task, participation),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TaskSections extends StatelessWidget {
  const _TaskSections({
    required this.data,
    required this.today,
    required this.userId,
    required this.onOpen,
    required this.onTake,
    required this.onComplete,
  });
  final TaskListData data;
  final DateTime today;
  final String userId;
  final ValueChanged<HouseholdTask> onOpen;
  final ValueChanged<HouseholdTask> onTake;
  final void Function(HouseholdTask, Participation) onComplete;

  Widget _card(HouseholdTask task) {
    final mine = task.participationOf(userId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TaskCard(
        task: task,
        today: today,
        myUserId: userId,
        onOpen: () => onOpen(task),
        onTake: () => onTake(task),
        onComplete: mine == null ? null : () => onComplete(task, mine),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = <DateTime, List<HouseholdTask>>{};
    for (final task in data.upcoming) {
      days.putIfAbsent(TaskDates.dateOnly(task.dueDate), () => []).add(task);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.overdue.isNotEmpty) ...[
          SectionLabel(label: TaskStrings.overdue, count: data.overdue.length),
          const SizedBox(height: 12),
          ...data.overdue.map(_card),
        ],
        for (final entry in days.entries) ...[
          SectionLabel(
            label: TaskStrings.relativeDay(entry.key, today),
            count: entry.value.length,
            trailing: TaskStrings.duration(
              entry.value.fold(
                0,
                (total, task) => total + task.estimatedDurationMinutes,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...entry.value.map(_card),
        ],
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();
  @override
  Widget build(BuildContext context) => const AppCard(
    padding: EdgeInsets.all(24),
    child: Column(
      children: [
        IconTile(
          icon: AppIcons.checkCircleLarge,
          background: AppColors.successSubtle,
          color: AppColors.iconSuccess,
          size: 48,
        ),
        SizedBox(height: 12),
        Text(
          TaskStrings.emptyTitle,
          style: AppTypography.titleMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 6),
        Text(
          TaskStrings.emptyBody,
          style: AppTypography.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
