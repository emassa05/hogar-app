import 'package:flutter/material.dart';

import '../../../../core/motion/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../domain/task_entities.dart';
import '../task_strings.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.person, this.size = 28, super.key});
  final TaskPerson person;
  final double size;
  @override
  Widget build(BuildContext context) => AvatarCircle(
    avatar: person.avatar,
    name: person.displayName,
    size: size,
    semanticLabel: person.displayName,
  );
}

enum TagTone { danger, warning, neutral, success, brand }

class StatusTag extends StatelessWidget {
  const StatusTag({required this.label, required this.tone, super.key});
  final String label;
  final TagTone tone;

  (Color, Color) get _colors => switch (tone) {
    TagTone.danger => (AppColors.dangerSubtle, AppColors.danger),
    TagTone.warning => (AppColors.warningSubtle, AppColors.warning),
    TagTone.neutral => (AppColors.sunken, AppColors.textSecondary),
    TagTone.success => (AppColors.successSubtle, AppColors.success),
    TagTone.brand => (AppColors.brandSubtle, AppColors.brand),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(color: foreground),
      ),
    );
  }
}

(String, TagTone)? taskTag(HouseholdTask task) {
  if (task.isCompleted) return (TaskStrings.completedTag, TagTone.success);
  if (task.status == TaskStatus.overdue) {
    return (TaskStrings.overdueTag, TagTone.danger);
  }
  if (task.assignees.isEmpty) {
    return (TaskStrings.unassignedTag, TagTone.neutral);
  }
  return null;
}

class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onSelected,
    super.key,
  });
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.sunken,
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
    child: Row(
      children: [
        for (final (index, value) in values.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: value == selected,
              label: labels[index],
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value == selected
                        ? AppColors.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    boxShadow: value == selected
                        ? AppShadows.elevationSmall
                        : null,
                  ),
                  child: Text(
                    labels[index],
                    style: AppTypography.labelLarge.copyWith(
                      color: value == selected
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class DayStrip extends StatelessWidget {
  const DayStrip({
    required this.selected,
    required this.today,
    required this.onSelected,
    super.key,
  });
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;
  @override
  Widget build(BuildContext context) {
    final start = TaskDates.startOfWeek(selected);
    return Row(
      children: [
        for (var offset = 0; offset < 7; offset++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: offset == 6 ? 0 : 6),
              child: _DayCell(
                day: TaskDates.addDays(start, offset),
                selected:
                    TaskDates.daysBetween(
                      TaskDates.addDays(start, offset),
                      selected,
                    ) ==
                    0,
                isToday:
                    TaskDates.daysBetween(
                      TaskDates.addDays(start, offset),
                      today,
                    ) ==
                    0,
                onTap: () => onSelected(TaskDates.addDays(start, offset)),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });
  final DateTime day;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.inverse : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: '${TaskStrings.weekdayLong(day)} ${day.day}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.neutralStrong : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(
              color: selected ? AppColors.neutralStrong : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                TaskStrings.weekdayLetter(day),
                style: AppTypography.labelMedium.copyWith(color: foreground),
              ),
              Text(
                '${day.day}',
                style: AppTypography.titleSmall.copyWith(color: foreground),
              ),
              const SizedBox(height: 2),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday
                      ? (selected ? AppColors.inverse : AppColors.brand)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.today,
    required this.myUserId,
    required this.onOpen,
    this.onTake,
    this.onComplete,
    super.key,
  });
  final HouseholdTask task;
  final DateTime today;
  final String myUserId;
  final VoidCallback onOpen;
  final VoidCallback? onTake;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final tag = taskTag(task);
    final free = task.assignees.isEmpty && !task.isCompleted;
    final overdue = task.status == TaskStatus.overdue;
    final mine = task.participationOf(myUserId);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  task.dueTime ?? '—',
                  style: AppTypography.dataMedium.copyWith(
                    color: overdue ? AppColors.danger : AppColors.textSecondary,
                  ),
                ),
                if (TaskDates.daysBetween(today, task.dueDate) != 0)
                  Text(
                    TaskStrings.relativeDay(task.dueDate, today).toLowerCase(),
                    style: AppTypography.caption,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            button: true,
            label: '${TaskStrings.openTask}: ${task.title}',
            child: PressableScale(
              child: Material(
                color: overdue
                    ? AppColors.dangerSubtle
                    : free
                    ? AppColors.surface.withValues(alpha: 0.6)
                    : AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  side: BorderSide(
                    color: free ? AppColors.borderStrong : AppColors.border,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (tag != null) ...[
                                StatusTag(label: tag.$1, tone: tag.$2),
                                const SizedBox(height: 8),
                              ],
                              Text(
                                task.title,
                                style: AppTypography.titleMedium.copyWith(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${TaskStrings.duration(task.estimatedDurationMinutes)} · ${task.categoryName}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _TaskTrailing(
                          task: task,
                          mine: mine,
                          onTake: onTake,
                          onComplete: onComplete,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskTrailing extends StatelessWidget {
  const _TaskTrailing({
    required this.task,
    required this.mine,
    required this.onTake,
    required this.onComplete,
  });
  final HouseholdTask task;
  final Participation? mine;
  final VoidCallback? onTake;
  final VoidCallback? onComplete;
  @override
  Widget build(BuildContext context) {
    if (mine != null && !mine!.isCompleted && onComplete != null) {
      return Semantics(
        button: true,
        label: '${TaskStrings.complete}: ${task.title}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onComplete,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderStrong, width: 1.5),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (task.hasFreeParticipation && mine == null && onTake != null) {
      return SizedBox(
        width: 96,
        child: PrimaryButton(
          label: TaskStrings.take,
          compact: true,
          onPressed: onTake,
        ),
      );
    }
    if (task.assignees.isNotEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final person in task.assignees.take(3))
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: PersonAvatar(person: person),
            ),
        ],
      );
    }
    if (task.isCompleted) {
      return const AppIcon(AppIcons.checkCircle, color: AppColors.iconSuccess);
    }
    return const SizedBox.shrink();
  }
}

class SheetFrame extends StatelessWidget {
  const SheetFrame({required this.children, this.title, super.key});
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (title != null) ...[
              Semantics(
                header: true,
                child: Text(title!, style: AppTypography.titleMedium),
              ),
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
    ),
  );
}

Future<T?> showTaskSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: builder,
    );

class ActionRow extends StatelessWidget {
  const ActionRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.danger = false,
    super.key,
  });
  final AppIcons icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$title. $body',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: danger ? AppColors.dangerSubtle : AppColors.brandSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: AppIcon(
                icon,
                color: danger ? AppColors.iconDanger : AppColors.iconBrand,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: danger ? AppColors.danger : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AppTypography.bodySmall),
                ],
              ),
            ),
            const AppIcon(AppIcons.chevronRight, color: AppColors.iconTertiary),
          ],
        ),
      ),
    ),
  );
}

class ScaleSelector extends StatelessWidget {
  const ScaleSelector({
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
    super.key,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final String? help;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.labelLarge)),
          Text(
            TaskStrings.scaleLabel(value),
            style: AppTypography.labelMedium.copyWith(color: AppColors.brand),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          for (var level = 1; level <= 5; level++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: level == 5 ? 0 : 6),
                child: Semantics(
                  button: true,
                  selected: level == value,
                  label: '$label ${TaskStrings.scaleLabel(level)}',
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(level),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: level <= value
                            ? AppColors.brand
                            : AppColors.sunken,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Text(
                        '$level',
                        style: AppTypography.labelLarge.copyWith(
                          color: level <= value
                              ? AppColors.inverse
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(TaskStrings.lowScale, style: AppTypography.caption),
          Text(TaskStrings.highScale, style: AppTypography.caption),
        ],
      ),
      if (help != null) ...[
        const SizedBox(height: 6),
        Text(help!, style: AppTypography.bodySmall),
      ],
    ],
  );
}
