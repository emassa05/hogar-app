import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../../routines/presentation/routine_strings.dart';
import '../../../swaps/presentation/swap_controllers.dart';
import '../../../swaps/presentation/swap_strings.dart';
import '../../../swaps/presentation/widgets/propose_swap_sheet.dart';
import '../../domain/task_entities.dart';
import '../task_category_visuals.dart';
import '../task_controllers.dart';
import '../task_state.dart';
import '../task_strings.dart';
import 'task_widgets.dart';

const _minuteStep = 5;
const _maxMinutes = 1440;

class CompleteTaskSheet extends ConsumerStatefulWidget {
  const CompleteTaskSheet({
    required this.task,
    required this.participation,
    super.key,
  });
  final HouseholdTask task;
  final Participation participation;
  @override
  ConsumerState<CompleteTaskSheet> createState() => _CompleteTaskSheetState();
}

class _CompleteTaskSheetState extends ConsumerState<CompleteTaskSheet> {
  final _action = IdempotentAction();
  late int _minutes = widget.task.estimatedDurationMinutes;

  Future<void> _submit() async {
    final completed = await ref
        .read(taskActionsProvider(widget.task.householdId).notifier)
        .complete(widget.task, widget.participation, _minutes, _action.key);
    if (completed != null && mounted) Navigator.of(context).pop(completed);
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(taskActionsProvider(widget.task.householdId));
    return SheetFrame(
      title: TaskStrings.completeTask,
      closable: true,
      leading: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.successSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const AppIcon(
          AppIcons.check,
          size: 20,
          color: AppColors.inverse,
        ),
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.sunken,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      TaskStrings.howLong,
                      style: AppTypography.cardTitle,
                    ),
                  ),
                  Text(
                    TaskStrings.estimated(widget.task.estimatedDurationMinutes),
                    style: AppTypography.dataSmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              MinutesStepper(
                value: _minutes,
                onChanged: (value) => setState(() => _minutes = value),
              ),
              const SizedBox(height: 10),
              const Text(
                TaskStrings.realTimeHelp,
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        PrimaryButton(
          label: TaskStrings.register,
          compact: true,
          leadingIcon: AppIcons.check,
          loading: actions.busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class MinutesStepper extends StatelessWidget {
  const MinutesStepper({
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = _maxMinutes,
    this.step = _minuteStep,
    this.unit = TaskStrings.minutesUnit,
    this.lessLabel = TaskStrings.lessMinutes,
    this.moreLabel = TaskStrings.moreMinutes,
    super.key,
  });
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;
  final String unit;
  final String lessLabel;
  final String moreLabel;

  void _change(int delta) => onChanged((value + delta).clamp(min, max));

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _StepperButton(
        label: lessLabel,
        icon: AppIcons.minus,
        onPressed: value > min ? () => _change(-step) : null,
      ),
      Expanded(
        child: Semantics(
          liveRegion: true,
          label: '$value $unit',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$value',
                style: AppTypography.screenTitle.copyWith(height: 34 / 32),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
      _StepperButton(
        label: moreLabel,
        icon: AppIcons.plus,
        onPressed: value < max ? () => _change(step) : null,
      ),
    ],
  );
}

class DurationSheet extends StatefulWidget {
  const DurationSheet({required this.initial, super.key});
  final int initial;
  @override
  State<DurationSheet> createState() => _DurationSheetState();
}

class _DurationSheetState extends State<DurationSheet> {
  late int _minutes = widget.initial;
  @override
  Widget build(BuildContext context) => SheetFrame(
    title: TaskStrings.durationLabel,
    closable: true,
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.sunken,
          borderRadius: BorderRadius.circular(14),
        ),
        child: MinutesStepper(
          value: _minutes,
          onChanged: (value) => setState(() => _minutes = value),
        ),
      ),
      PrimaryButton(
        label: AppStrings.confirm,
        compact: true,
        onPressed: () => Navigator.of(context).pop(_minutes),
      ),
    ],
  );
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final AppIcons icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: onPressed == null ? AppColors.border : AppColors.borderStrong,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AppIcon(
              icon,
              size: 20,
              color: onPressed == null
                  ? AppColors.textDisabled
                  : AppColors.iconPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}

class TakeTaskSheet extends ConsumerStatefulWidget {
  const TakeTaskSheet({required this.task, required this.today, super.key});
  final HouseholdTask task;
  final DateTime today;
  @override
  ConsumerState<TakeTaskSheet> createState() => _TakeTaskSheetState();
}

class _TakeTaskSheetState extends ConsumerState<TakeTaskSheet> {
  final _action = IdempotentAction();

  Future<void> _submit() async {
    final participation = widget.task.firstFreeParticipation;
    if (participation == null) return;
    final taken = await ref
        .read(taskActionsProvider(widget.task.householdId).notifier)
        .take(widget.task, participation, _action.key);
    if (taken != null && mounted) Navigator.of(context).pop(taken);
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(taskActionsProvider(widget.task.householdId));
    final task = widget.task;
    return SheetFrame(
      title: TaskStrings.takeTitle,
      gap: 10,
      children: [
        Text(
          TaskStrings.takeBody(task.estimatedDurationMinutes),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        TaskSummaryCard(task: task, today: widget.today),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        SheetButtons(
          primary: PrimaryButton(
            label: AppStrings.confirm,
            compact: true,
            loading: actions.busy,
            onPressed: _submit,
          ),
          busy: actions.busy,
        ),
      ],
    );
  }
}

class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({required this.task, required this.today, super.key});
  final HouseholdTask task;
  final DateTime today;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F8FB),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Row(
      children: [
        CategoryBadge(categoryKey: task.categoryKey, size: 40, radius: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: AppTypography.cardTitle),
              const SizedBox(height: 2),
              Text(
                '${TaskStrings.dueLabel(task, today)} · '
                '${TaskStrings.duration(task.estimatedDurationMinutes)} · '
                '${task.categoryName}',
                style: AppTypography.dataSmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class DeleteTaskSheet extends ConsumerWidget {
  const DeleteTaskSheet({required this.task, super.key});
  final HouseholdTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(taskActionsProvider(task.householdId));
    return SheetFrame(
      title: TaskStrings.deleteTitle(task.title),
      gap: 10,
      children: [
        Text(
          TaskStrings.deleteBody,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        SheetButtons(
          primary: DangerButton(
            label: TaskStrings.deleteConfirm,
            loading: actions.busy,
            onPressed: () async {
              final navigator = Navigator.of(context);
              final deleted = await ref
                  .read(taskActionsProvider(task.householdId).notifier)
                  .delete(task);
              if (deleted) navigator.pop(true);
            },
          ),
          busy: actions.busy,
        ),
      ],
    );
  }
}

class SheetButtons extends StatelessWidget {
  const SheetButtons({required this.primary, required this.busy, super.key});
  final Widget primary;
  final bool busy;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        const SizedBox(height: 8),
        SecondaryButton(
          label: AppStrings.cancel,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

class DangerButton extends StatelessWidget {
  const DangerButton({
    required this.label,
    required this.loading,
    required this.onPressed,
    super.key,
  });
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: AppColors.iconDanger,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 48,
          child: Center(
            child: loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.inverse,
                    ),
                  )
                : Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.inverse,
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

enum TaskMenuAction { edit, reassign, proposeSwap, release, endRoutine, delete }

class TaskActionsSheet extends ConsumerWidget {
  const TaskActionsSheet({
    required this.task,
    required this.today,
    required this.canRelease,
    required this.userId,
    this.canReassign = false,
    super.key,
  });
  final HouseholdTask task;
  final DateTime today;
  final bool canRelease;
  final String? userId;
  final bool canReassign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidates = canRelease
        ? ref.watch(swapCandidatesProvider(task.householdId))
        : null;
    final reason = candidates?.when(
      data: (tasks) => swapCandidatesFor(tasks, task, userId!).isEmpty
          ? SwapStrings.noCandidates
          : null,
      loading: () => SwapStrings.checking,
      error: (_, _) => SwapStrings.unavailable,
    );
    return SheetFrame(
      title: task.title,
      subtitle: [
        task.categoryName,
        TaskStrings.dueLabel(task, today),
        ...task.assignees.map((person) => person.displayName),
      ].join(' · '),
      closable: true,
      leading: CategoryBadge(
        categoryKey: task.categoryKey,
        size: 42,
        iconSize: 24,
        radius: 12,
      ),
      children: [
        if (!task.isCompleted || canRelease)
          SheetActionGroup(
            actions: [
              if (!task.isCompleted)
                SheetAction(
                  icon: AppIcons.pencil,
                  iconColor: AppColors.iconBrand,
                  iconBackground: AppColors.categoryOneSubtle,
                  title: TaskStrings.editTask,
                  body: TaskStrings.editTaskBody,
                  onTap: () => Navigator.of(context).pop(TaskMenuAction.edit),
                ),
              if (canReassign)
                SheetAction(
                  icon: AppIcons.users,
                  iconColor: AppColors.categorySixText,
                  iconBackground: AppColors.categorySixSubtle,
                  title: TaskStrings.reassign,
                  body: TaskStrings.reassignBody,
                  onTap: () =>
                      Navigator.of(context).pop(TaskMenuAction.reassign),
                ),
              if (canRelease)
                SheetAction(
                  icon: AppIcons.swap,
                  iconColor: AppColors.iconBrand,
                  iconBackground: AppColors.brandSubtle,
                  title: SwapStrings.propose,
                  body: reason ?? SwapStrings.proposeBody,
                  showChevron: reason == null,
                  onTap: reason != null
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pop(TaskMenuAction.proposeSwap),
                ),
              if (canRelease)
                SheetAction(
                  icon: AppIcons.hand,
                  iconColor: AppColors.categorySixText,
                  iconBackground: AppColors.categorySixSubtle,
                  title: TaskStrings.release,
                  body: TaskStrings.releaseBody,
                  onTap: () =>
                      Navigator.of(context).pop(TaskMenuAction.release),
                ),
            ],
          ),
        SheetActionGroup(
          actions: [
            if (task.routineId != null)
              SheetAction(
                icon: AppIcons.repeat,
                iconColor: AppColors.iconDanger,
                iconBackground: AppColors.dangerSubtle,
                title: RoutineStrings.endRoutine,
                body: RoutineStrings.endRoutineBody,
                danger: true,
                showChevron: false,
                onTap: () =>
                    Navigator.of(context).pop(TaskMenuAction.endRoutine),
              ),
            SheetAction(
              icon: AppIcons.trash,
              iconColor: AppColors.iconDanger,
              iconBackground: AppColors.dangerSubtle,
              title: TaskStrings.deleteTask,
              body: TaskStrings.deleteTaskBody,
              danger: true,
              showChevron: false,
              onTap: () => Navigator.of(context).pop(TaskMenuAction.delete),
            ),
          ],
        ),
      ],
    );
  }
}

class TaskFiltersSheet extends StatefulWidget {
  const TaskFiltersSheet({
    required this.filters,
    required this.categories,
    super.key,
  });
  final TaskListFilters filters;
  final List<TaskCategory> categories;
  @override
  State<TaskFiltersSheet> createState() => _TaskFiltersSheetState();
}

class _TaskFiltersSheetState extends State<TaskFiltersSheet> {
  late Set<TaskStatus> _statuses = {...widget.filters.statuses};
  late TaskPeriod _period = widget.filters.period;
  late String? _categoryKey = widget.filters.categoryKey;

  void _toggle(TaskStatus status) => setState(
    () => _statuses.contains(status)
        ? _statuses.remove(status)
        : _statuses.add(status),
  );

  Widget _group(String label, List<Widget> pills) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textTertiary,
          letterSpacing: 0.06,
        ),
      ),
      const SizedBox(height: 2),
      Wrap(spacing: 8, children: pills),
    ],
  );

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: TaskStrings.filters,
    closable: true,
    gap: 18,
    children: [
      _group(TaskStrings.status, [
        for (final status in TaskStatus.values)
          TaskChoicePill(
            label: TaskStrings.statusLabel(status),
            selected: _statuses.contains(status),
            onTap: () => _toggle(status),
          ),
      ]),
      _group(TaskStrings.category, [
        for (final category in widget.categories)
          TaskChoicePill(
            label: category.name,
            selected: _categoryKey == category.key,
            onTap: () => setState(
              () => _categoryKey = _categoryKey == category.key
                  ? null
                  : category.key,
            ),
          ),
      ]),
      _group(TaskStrings.period, [
        for (final period in TaskPeriod.values)
          TaskChoicePill(
            label: TaskStrings.periodLabel(period),
            selected: _period == period,
            onTap: () => setState(() => _period = period),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            SecondaryButton(
              label: TaskStrings.clearFilters,
              expand: false,
              onPressed: () => setState(() {
                _statuses = {...defaultTaskStatuses};
                _period = TaskPeriod.week;
                _categoryKey = null;
              }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: TaskStrings.showResults,
                compact: true,
                onPressed: () => Navigator.of(context).pop(
                  TaskFilterChoice(
                    statuses: _statuses,
                    period: _period,
                    categoryKey: _categoryKey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class TaskFilterChoice {
  const TaskFilterChoice({
    required this.statuses,
    required this.period,
    required this.categoryKey,
  });
  final Set<TaskStatus> statuses;
  final TaskPeriod period;
  final String? categoryKey;
}

class CategorySheet extends StatelessWidget {
  const CategorySheet({
    required this.categories,
    required this.selected,
    super.key,
  });
  final List<TaskCategory> categories;
  final String? selected;

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: TaskStrings.chooseCategory,
    subtitle: TaskStrings.chooseCategoryBody,
    closable: true,
    gap: 14,
    children: [
      SheetActionGroup(
        actions: [
          for (final category in categories)
            _categoryAction(context, category, category.key == selected),
        ],
      ),
    ],
  );

  SheetAction _categoryAction(
    BuildContext context,
    TaskCategory category,
    bool isSelected,
  ) {
    final visual = taskCategoryVisual(category.key);
    return SheetAction(
      icon: visual.icon,
      iconColor: visual.color,
      iconBackground: isSelected ? AppColors.surface : visual.background,
      background: isSelected ? visual.background : null,
      title: category.name,
      body: visual.description,
      onTap: () => Navigator.of(context).pop(category),
      trailing: isSelected
          ? Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: visual.solid,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(
                AppIcons.check,
                size: 12,
                color: AppColors.inverse,
              ),
            )
          : Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
            ),
    );
  }
}
