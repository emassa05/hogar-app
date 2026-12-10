import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/selectable_chip.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../domain/task_entities.dart';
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

  void _change(int delta) =>
      setState(() => _minutes = (_minutes + delta).clamp(1, _maxMinutes));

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
      children: [
        Row(
          children: [
            Expanded(
              child: Text(TaskStrings.howLong, style: AppTypography.labelLarge),
            ),
            Text(
              TaskStrings.estimated(widget.task.estimatedDurationMinutes),
              style: AppTypography.dataSmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              _StepperButton(
                label: TaskStrings.lessMinutes,
                symbol: '−',
                onPressed: _minutes > 1 ? () => _change(-_minuteStep) : null,
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    TaskStrings.minutes(_minutes),
                    textAlign: TextAlign.center,
                    style: AppTypography.metric,
                  ),
                ),
              ),
              _StepperButton(
                label: TaskStrings.moreMinutes,
                symbol: '+',
                onPressed: _minutes < _maxMinutes
                    ? () => _change(_minuteStep)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(TaskStrings.realTimeHelp, style: AppTypography.bodySmall),
        if (actions.error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(error: actions.error!),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          label: TaskStrings.register,
          loading: actions.busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.label,
    required this.symbol,
    required this.onPressed,
  });
  final String label;
  final String symbol;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          symbol,
          style: AppTypography.titleLarge.copyWith(
            color: onPressed == null
                ? AppColors.textDisabled
                : AppColors.textPrimary,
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
      children: [
        Text(
          TaskStrings.takeBody(task.estimatedDurationMinutes),
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 12),
        AppCard(
          color: AppColors.sunken,
          borderColor: AppColors.sunken,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              Text(
                '${TaskStrings.dueLabel(task, widget.today)} · '
                '${TaskStrings.duration(task.estimatedDurationMinutes)} · '
                '${task.categoryName}',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
        if (actions.error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(error: actions.error!),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          label: AppStrings.confirm,
          loading: actions.busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        TextLinkButton(
          label: AppStrings.cancel,
          onPressed: actions.busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class DeleteTaskSheet extends ConsumerWidget {
  const DeleteTaskSheet({required this.task, super.key});
  final HouseholdTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(taskActionsProvider(task.householdId));
    return SheetFrame(
      title: TaskStrings.deleteTitle(task.title),
      children: [
        Text(TaskStrings.deleteBody, style: AppTypography.bodyMedium),
        if (actions.error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(error: actions.error!),
        ],
        const SizedBox(height: 16),
        _DangerButton(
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
        const SizedBox(height: 8),
        TextLinkButton(
          label: AppStrings.cancel,
          onPressed: actions.busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.danger,
        shape: const StadiumBorder(),
      ),
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.inverse,
              ),
            )
          : Text(label),
    ),
  );
}

enum TaskMenuAction { edit, release, delete }

class TaskActionsSheet extends StatelessWidget {
  const TaskActionsSheet({
    required this.task,
    required this.canRelease,
    super.key,
  });
  final HouseholdTask task;
  final bool canRelease;
  @override
  Widget build(BuildContext context) => SheetFrame(
    children: [
      Text(task.title, style: AppTypography.titleMedium),
      const SizedBox(height: 4),
      Text(task.categoryName, style: AppTypography.bodySmall),
      const SizedBox(height: 8),
      if (!task.isCompleted)
        ActionRow(
          icon: AppIcons.template,
          title: TaskStrings.editTask,
          body: TaskStrings.editTaskBody,
          onTap: () => Navigator.of(context).pop(TaskMenuAction.edit),
        ),
      if (canRelease)
        ActionRow(
          icon: AppIcons.handHeart,
          title: TaskStrings.release,
          body: TaskStrings.releaseBody,
          onTap: () => Navigator.of(context).pop(TaskMenuAction.release),
        ),
      ActionRow(
        icon: AppIcons.ban,
        title: TaskStrings.deleteTask,
        body: TaskStrings.deleteTaskBody,
        danger: true,
        onTap: () => Navigator.of(context).pop(TaskMenuAction.delete),
      ),
    ],
  );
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

  void _toggle(TaskStatus status, bool selected) => setState(
    () => selected ? _statuses.add(status) : _statuses.remove(status),
  );

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: TaskStrings.filters,
    children: [
      Text(TaskStrings.status, style: AppTypography.labelLarge),
      Wrap(
        spacing: 8,
        children: [
          for (final status in TaskStatus.values)
            SelectableChip(
              label: TaskStrings.statusLabel(status),
              selected: _statuses.contains(status),
              onSelected: (selected) => _toggle(status, selected),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text(TaskStrings.category, style: AppTypography.labelLarge),
      Wrap(
        spacing: 8,
        children: [
          SelectableChip(
            label: TaskStrings.anyCategory,
            selected: _categoryKey == null,
            onSelected: (_) => setState(() => _categoryKey = null),
          ),
          for (final category in widget.categories)
            SelectableChip(
              label: category.name,
              selected: _categoryKey == category.key,
              onSelected: (selected) =>
                  setState(() => _categoryKey = selected ? category.key : null),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text(TaskStrings.period, style: AppTypography.labelLarge),
      Wrap(
        spacing: 8,
        children: [
          SelectableChip(
            label: TaskStrings.thisWeek,
            selected: _period == TaskPeriod.week,
            onSelected: (_) => setState(() => _period = TaskPeriod.week),
          ),
          SelectableChip(
            label: TaskStrings.thisMonth,
            selected: _period == TaskPeriod.month,
            onSelected: (_) => setState(() => _period = TaskPeriod.month),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: SecondaryButton(
              label: TaskStrings.clearFilters,
              onPressed: () => setState(() {
                _statuses = {...defaultTaskStatuses};
                _period = TaskPeriod.week;
                _categoryKey = null;
              }),
            ),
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
    children: [
      for (final category in categories)
        Semantics(
          button: true,
          selected: category.key == selected,
          label: category.name,
          excludeSemantics: true,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(category),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  Expanded(
                    child: Text(category.name, style: AppTypography.bodyMedium),
                  ),
                  if (category.key == selected)
                    const AppIcon(
                      AppIcons.checkCircle,
                      color: AppColors.iconSuccess,
                    ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
