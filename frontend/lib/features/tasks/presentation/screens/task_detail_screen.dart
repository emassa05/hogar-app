import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../comments/presentation/widgets/task_comments_section.dart';
import '../../../households/domain/household_entities.dart';
import '../../../routines/presentation/routine_actions.dart';
import '../../../routines/presentation/widgets/end_routine_sheet.dart';
import '../../../swaps/domain/swap_request.dart';
import '../../../swaps/presentation/widgets/propose_swap_sheet.dart';
import '../../domain/task_entities.dart';
import '../task_category_visuals.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import '../widgets/reassign_task_sheet.dart';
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
    HouseholdDetail? household,
  ) async {
    final actions = ref.read(taskActionsProvider(householdId).notifier);
    final today = TaskDates.dateOnly(DateTime.now());
    final choice = await showTaskSheet<TaskMenuAction>(
      context,
      (_) => TaskActionsSheet(
        task: task,
        today: today,
        canRelease: mine != null && !mine.isCompleted,
        canReassign: household?.myRole == MemberRole.admin && !task.isCompleted,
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
      case TaskMenuAction.reassign:
        if (household == null) return;
        await showTaskSheet<HouseholdTask>(
          context,
          (_) => ReassignTaskSheet(
            task: task,
            members: household.members,
            today: today,
          ),
        );
      case TaskMenuAction.proposeSwap:
        final userId = ref.read(sessionControllerProvider).user?.id;
        if (mine == null || userId == null) return;
        final proposed = await showTaskSheet<SwapRequest>(
          context,
          (_) => ProposeSwapSheet(
            householdId: householdId,
            task: task,
            mine: mine,
            userId: userId,
          ),
        );
        if (proposed != null && context.mounted) {
          unawaited(
            context.pushNamed(
              RouteNames.swapDetail,
              pathParameters: {'swapId': proposed.id},
            ),
          );
        }
      case TaskMenuAction.release:
        await actions.release(task, mine!);
      case TaskMenuAction.endRoutine:
        ref.read(routineActionsProvider(householdId).notifier).clearError();
        final ended = await showTaskSheet<bool>(
          context,
          (_) => EndRoutineSheet(task: task),
        );
        if (ended == true && context.mounted) _back(context);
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
    final household = ref.watch(taskHouseholdProvider(householdId)).valueOrNull;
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
                    : () => _openMenu(context, ref, task, mine, household),
              ),
      ),
      child: AsyncContent<HouseholdTask>(
        value: value,
        onRetry: () => ref.invalidate(taskDetailProvider(householdId, taskId)),
        builder: (task) {
          final history = task.participations
              .where((participation) => participation.isCompleted)
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: _CategoryChip(task: task),
              ),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  task.title,
                  style: AppTypography.display.copyWith(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              if (task.description != null) ...[
                const SizedBox(height: 10),
                Text(
                  task.description!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _Summary(task: task, today: today),
              const SizedBox(height: 10),
              _WeightCard(task: task),
              if (actions.error != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(error: actions.error!),
              ],
              if (mine != null && !mine.isCompleted) ...[
                const SizedBox(height: 16),
                PrimaryButton(
                  label: TaskStrings.complete,
                  compact: true,
                  leadingIcon: AppIcons.check,
                  loading: actions.busy,
                  onPressed: () => _complete(context, ref, task, mine),
                ),
              ] else if (mine == null && task.hasFreeParticipation) ...[
                const SizedBox(height: 16),
                PrimaryButton(
                  label: TaskStrings.take,
                  compact: true,
                  leadingIcon: AppIcons.hand,
                  loading: actions.busy,
                  onPressed: () => _take(context, ref, task, today),
                ),
              ],
              const SizedBox(height: 20),
              TaskCommentsSection(
                householdId: householdId,
                taskId: taskId,
                userId: userId,
              ),
              if (history.isNotEmpty) ...[
                const SizedBox(height: 20),
                const SectionLabel(label: TaskStrings.history),
                const SizedBox(height: 16),
                for (final (index, participation) in history.indexed) ...[
                  if (index > 0) const SizedBox(height: 10),
                  _HistoryTile(participation: participation),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.task});
  final HouseholdTask task;
  @override
  Widget build(BuildContext context) {
    final visual = taskCategoryVisual(task.categoryKey);
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 4, 10, 4),
      decoration: BoxDecoration(
        color: visual.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: visual.solid,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            task.categoryName,
            style: AppTypography.labelMedium.copyWith(color: visual.color),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.task, required this.today});
  final HouseholdTask task;
  final DateTime today;

  static final _strong = AppTypography.bodyMedium.copyWith(
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  Widget get _dot => Text(
    '·',
    style: AppTypography.bodyMedium.copyWith(color: const Color(0xFF7C8493)),
  );

  @override
  Widget build(BuildContext context) {
    final people = task.assignees;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (people.isEmpty)
          Text(TaskStrings.unassignedTag, style: _strong)
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, person) in people.take(3).indexed)
                Padding(
                  padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
                  child: PersonAvatar(person: person, size: 22),
                ),
              const SizedBox(width: 6),
              Text(
                people.length == 1
                    ? people.single.displayName
                    : TaskStrings.people(people.length),
                style: _strong,
              ),
            ],
          ),
        _dot,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppIcons.clock,
              color: task.status == TaskStatus.overdue
                  ? AppColors.iconDanger
                  : AppColors.iconSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              TaskStrings.dueLabel(task, today),
              style: _strong.copyWith(
                color: task.status == TaskStatus.overdue
                    ? AppColors.danger
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        _dot,
        Text(
          TaskStrings.duration(task.estimatedDurationMinutes),
          style: _strong,
        ),
      ],
    );
  }
}

class _WeightCard extends StatefulWidget {
  const _WeightCard({required this.task});
  final HouseholdTask task;
  @override
  State<_WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends State<_WeightCard> {
  bool _expanded = false;

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.bodySmall)),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Semantics(
      button: true,
      expanded: _expanded,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        TaskStrings.weight,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: const AppIcon(
                        AppIcons.chevronDown,
                        size: 18,
                        color: AppColors.iconTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  TaskStrings.weightSummary(task),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                if (_expanded) ...[
                  const SizedBox(height: 4),
                  _row(
                    TaskStrings.durationLabel,
                    TaskStrings.duration(task.estimatedDurationMinutes),
                  ),
                  _row(TaskStrings.effort, TaskStrings.scaleLabel(task.effort)),
                  _row(
                    TaskStrings.mentalLoad,
                    TaskStrings.feminineScaleLabel(task.mentalLoad),
                  ),
                  _row(
                    TaskStrings.priority,
                    TaskStrings.priorityLabel(task.priority),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.participation});
  final Participation participation;
  @override
  Widget build(BuildContext context) {
    final completedAt = participation.completedAt?.toLocal();
    final minutes = participation.actualDurationMinutes;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.check, size: 16, color: AppColors.iconSuccess),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participation.assignee == null
                      ? TaskStrings.completed
                      : TaskStrings.completedBy(
                          participation.assignee!.displayName,
                        ),
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (completedAt != null || minutes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (completedAt != null)
                        TaskStrings.historyDate(completedAt),
                      if (minutes != null)
                        TaskStrings.registeredMinutes(minutes),
                    ].join(' · '),
                    style: AppTypography.dataSmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
