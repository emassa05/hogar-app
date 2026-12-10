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
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../domain/task_entities.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import '../widgets/task_sheets.dart';
import '../widgets/task_widgets.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({
    required this.householdId,
    required this.taskId,
    super.key,
  });
  final String householdId;
  final String taskId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.tasks);
    }
  }

  Future<void> _openMenu(
    BuildContext context,
    WidgetRef ref,
    HouseholdTask task,
    Participation? mine,
  ) async {
    final actions = ref.read(taskActionsProvider(householdId).notifier);
    final choice = await showTaskSheet<TaskMenuAction>(
      context,
      (_) => TaskActionsSheet(
        task: task,
        canRelease: mine != null && !mine.isCompleted,
      ),
    );
    if (!context.mounted || choice == null) return;
    actions.clearError();
    switch (choice) {
      case TaskMenuAction.edit:
        unawaited(
          context.pushNamed(
            RouteNames.taskEdit,
            pathParameters: {'taskId': task.id},
          ),
        );
      case TaskMenuAction.release:
        await actions.release(task, mine!);
      case TaskMenuAction.delete:
        final deleted = await showTaskSheet<bool>(
          context,
          (_) => DeleteTaskSheet(task: task),
        );
        if (deleted == true && context.mounted) _back(context);
    }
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(taskDetailProvider(householdId, taskId));
    final actions = ref.watch(taskActionsProvider(householdId));
    final userId = ref.watch(
      sessionControllerProvider.select((value) => value.user?.id),
    );
    final today = TaskDates.dateOnly(DateTime.now());
    final task = value.valueOrNull;
    final mine = task == null || userId == null
        ? null
        : task.participationOf(userId);
    return AppScaffold(
      variant: ScaffoldVariant.household,
      header: StepHeader(
        title: TaskStrings.taskDetail,
        onBack: () => _back(context),
        trailing: task == null
            ? null
            : HeaderIconButton(
                icon: AppIcons.more,
                tooltip: TaskStrings.moreActions,
                onPressed: actions.busy
                    ? null
                    : () => _openMenu(context, ref, task, mine),
              ),
      ),
      child: AsyncContent<HouseholdTask>(
        value: value,
        onRetry: () => ref.invalidate(taskDetailProvider(householdId, taskId)),
        builder: (task) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: StatusTag(label: task.categoryName, tone: TagTone.neutral),
            ),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(task.title, style: AppTypography.display),
            ),
            if (task.description != null) ...[
              const SizedBox(height: 10),
              Text(task.description!, style: AppTypography.bodyMedium),
            ],
            const SizedBox(height: 14),
            _Summary(task: task, today: today),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(TaskStrings.weight, style: AppTypography.cardTitle),
                  const SizedBox(height: 6),
                  Text(
                    TaskStrings.weightSummary(task),
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (actions.error != null) ...[
              ErrorBanner(error: actions.error!),
              const SizedBox(height: 12),
            ],
            if (mine != null && !mine.isCompleted)
              PrimaryButton(
                label: TaskStrings.complete,
                loading: actions.busy,
                onPressed: () => _complete(context, ref, task, mine),
              )
            else if (mine == null && task.hasFreeParticipation)
              PrimaryButton(
                label: TaskStrings.take,
                loading: actions.busy,
                onPressed: () => _take(context, ref, task, today),
              ),
            const SizedBox(height: 20),
            SectionLabel(
              label: TaskStrings.participations,
              count: task.participations.length,
            ),
            const SizedBox(height: 12),
            for (final participation in task.participations)
              _ParticipationTile(participation: participation, today: today),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.task, required this.today});
  final HouseholdTask task;
  final DateTime today;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final person in task.assignees)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PersonAvatar(person: person, size: 24),
            const SizedBox(width: 6),
            Text(person.displayName, style: AppTypography.labelLarge),
          ],
        ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.clock, color: AppColors.iconSecondary),
          const SizedBox(width: 4),
          Text(
            TaskStrings.dueLabel(task, today),
            style: AppTypography.labelLarge.copyWith(
              color: task.status == TaskStatus.overdue
                  ? AppColors.danger
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
      Text(
        TaskStrings.duration(task.estimatedDurationMinutes),
        style: AppTypography.labelLarge,
      ),
    ],
  );
}

class _ParticipationTile extends StatelessWidget {
  const _ParticipationTile({required this.participation, required this.today});
  final Participation participation;
  final DateTime today;
  @override
  Widget build(BuildContext context) {
    final person = participation.assignee;
    final completedAt = participation.completedAt?.toLocal();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (person == null)
              const IconTile(
                icon: AppIcons.plus,
                background: AppColors.sunken,
                color: AppColors.iconSecondary,
                size: 28,
              )
            else
              PersonAvatar(person: person),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    participation.isCompleted && person != null
                        ? TaskStrings.completedBy(person.displayName)
                        : person?.displayName ?? TaskStrings.freeSpot,
                    style: AppTypography.labelLarge,
                  ),
                  if (completedAt != null)
                    Text(
                      [
                        TaskStrings.relativeDay(
                          TaskDates.dateOnly(completedAt),
                          today,
                        ),
                        if (participation.actualDurationMinutes != null)
                          TaskStrings.registeredMinutes(
                            participation.actualDurationMinutes!,
                          ),
                      ].join(' · '),
                      style: AppTypography.dataSmall,
                    ),
                ],
              ),
            ),
            if (participation.isCompleted)
              const AppIcon(AppIcons.checkCircle, color: AppColors.iconSuccess),
          ],
        ),
      ),
    );
  }
}
