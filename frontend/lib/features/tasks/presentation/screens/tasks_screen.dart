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
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/floating_add_button.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../../core/widgets/tab_layout.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../swaps/presentation/widgets/incoming_swaps_banner.dart';
import '../../domain/task_entities.dart';
import '../../domain/task_repository.dart';
import '../task_controllers.dart';
import '../task_state.dart';
import '../task_strings.dart';
import '../widgets/task_list_widgets.dart';
import '../widgets/task_sheets.dart';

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
    final choice = await showAppSheet<TaskFilterChoice>(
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

  Future<void> _take(
    BuildContext context,
    WidgetRef ref,
    HouseholdTask task,
    DateTime today,
  ) async {
    ref.read(taskActionsProvider(householdId).notifier).clearError();
    await showAppSheet<HouseholdTask>(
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
    await showAppSheet<HouseholdTask>(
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
    final upcoming = tasks.valueOrNull?.upcoming ?? const <HouseholdTask>[];
    return TabLayout(
      tab: AppTab.tasks,
      title: TaskStrings.tasks,
      bodyPadding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      actions: [
        HeaderIconButton(
          icon: AppIcons.filter,
          tooltip: filters.isFiltered
              ? TaskStrings.activeFilters
              : TaskStrings.filters,
          onPressed: () => _openFilters(context, ref, filters),
        ),
      ],
      headerBottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedTabs<AssigneeFilter>(
            values: AssigneeFilter.values,
            selected: filters.assignee,
            labelOf: (value) => switch (value) {
              AssigneeFilter.all => TaskStrings.all,
              AssigneeFilter.mine => TaskStrings.mine,
              AssigneeFilter.free => TaskStrings.available,
            },
            onSelected: controller.selectAssignee,
          ),
          const SizedBox(height: 12),
          DayStrip(
            selected: filters.selectedDay,
            today: today,
            onSelected: controller.selectDay,
            busyDays: {
              for (final task in upcoming)
                if (!task.isCompleted) TaskDates.dateOnly(task.dueDate),
            },
            priorityDays: {
              for (final task in upcoming)
                if (!task.isCompleted && task.priority == TaskPriority.high)
                  TaskDates.dateOnly(task.dueDate),
            },
          ),
        ],
      ),
      floatingAction: FloatingAddButton(
        label: TaskStrings.newTask,
        onPressed: () => unawaited(context.pushNamed(RouteNames.taskCreate)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IncomingSwapsBanner(householdId: householdId),
          AsyncContent<TaskListData>(
            value: tasks,
            onRetry: () => ref.invalidate(taskListProvider(householdId)),
            builder: (data) => data.isEmpty
                ? _EmptyTasks(
                    onReset:
                        filters.isFiltered ||
                            filters.assignee != AssigneeFilter.all ||
                            filters.selectedDay !=
                                TaskDates.dateOnly(DateTime.now())
                        ? () => ref.invalidate(
                            taskListFiltersControllerProvider(householdId),
                          )
                        : null,
                  )
                : _TaskTimeline(
                    data: data,
                    today: today,
                    userId: userId ?? '',
                    onOpen: (task) => unawaited(
                      context.pushNamed(
                        RouteNames.taskDetail,
                        pathParameters: {'taskId': task.id},
                      ),
                    ),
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

class _TaskTimeline extends StatelessWidget {
  const _TaskTimeline({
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

  List<Widget> _group(List<HouseholdTask> tasks, {HouseholdTask? next}) => [
    for (final (index, task) in tasks.indexed)
      TaskTimelineRow(
        task: task,
        tone: toneOf(task, today, isNext: identical(task, next)),
        today: today,
        myUserId: userId,
        connected: index < tasks.length - 1,
        onOpen: () => onOpen(task),
        onTake: () => onTake(task),
        onComplete: switch (task.participationOf(userId)) {
          final mine? => () => onComplete(task, mine),
          null => null,
        },
      ),
  ];

  Widget _header(String label, int count, {String? trailing}) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: SectionLabel(label: label, count: count, trailing: trailing),
  );

  @override
  Widget build(BuildContext context) {
    final days = <DateTime, List<HouseholdTask>>{};
    for (final task in data.upcoming) {
      days.putIfAbsent(TaskDates.dateOnly(task.dueDate), () => []).add(task);
    }
    final next = days[today]
        ?.where((task) => !task.isCompleted && task.assignees.isNotEmpty)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.overdue.isNotEmpty) ...[
          _header(TaskStrings.overdue, data.overdue.length),
          ..._group(data.overdue),
        ],
        for (final MapEntry(key: day, value: tasks) in days.entries) ...[
          _header(
            TaskStrings.relativeDay(day, today),
            tasks.length,
            trailing: TaskStrings.duration(
              tasks.fold(
                0,
                (total, task) => total + task.estimatedDurationMinutes,
              ),
            ),
          ),
          ..._group(tasks, next: next),
        ],
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.onReset});
  final VoidCallback? onReset;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const IconTile(
            icon: AppIcons.checkCircleLarge,
            background: AppColors.successSubtle,
            color: AppColors.iconSuccess,
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            TaskStrings.emptyTitle,
            style: AppTypography.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Text(
            TaskStrings.emptyBody,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (onReset != null)
            SecondaryButton(label: TaskStrings.resetFilters, onPressed: onReset)
          else
            PrimaryButton(
              label: TaskStrings.createTask,
              compact: true,
              onPressed: () => context.pushNamed(RouteNames.taskCreate),
            ),
        ],
      ),
    ),
  );
}
