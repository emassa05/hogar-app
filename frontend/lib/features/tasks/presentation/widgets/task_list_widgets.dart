import 'package:flutter/material.dart';

import '../../../../core/motion/pressable_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_outline.dart';
import '../../domain/task_entities.dart';
import '../task_strings.dart';
import 'task_widgets.dart';

enum TaskTone { overdue, next, upcoming, today, free, completed }

TaskTone toneOf(HouseholdTask task, DateTime today, {required bool isNext}) {
  if (task.isCompleted) return TaskTone.completed;
  if (task.status == TaskStatus.overdue) return TaskTone.overdue;
  if (task.assignees.isEmpty) return TaskTone.free;
  if (isNext) return TaskTone.next;
  return TaskDates.daysBetween(today, task.dueDate) > 0
      ? TaskTone.upcoming
      : TaskTone.today;
}

extension on TaskTone {
  Color get accent => switch (this) {
    TaskTone.overdue => AppColors.danger,
    TaskTone.next => AppColors.warning,
    TaskTone.upcoming => AppColors.success,
    TaskTone.today ||
    TaskTone.free ||
    TaskTone.completed => AppColors.textTertiary,
  };

  Color get dot => switch (this) {
    TaskTone.overdue => AppColors.iconDanger,
    TaskTone.next => AppColors.iconWarning,
    TaskTone.upcoming => AppColors.iconSuccess,
    TaskTone.today ||
    TaskTone.free ||
    TaskTone.completed => AppColors.borderStrong,
  };

  Color? get tint => switch (this) {
    TaskTone.overdue => const Color(0xFFFEE9E9),
    TaskTone.next => const Color(0xFFFFF3D6),
    TaskTone.upcoming => const Color(0xFFE4F9ED),
    TaskTone.today || TaskTone.completed => const Color(0xFFF2F4F9),
    TaskTone.free => null,
  };
}

class DayStrip extends StatelessWidget {
  const DayStrip({
    required this.selected,
    required this.today,
    required this.onSelected,
    this.busyDays = const {},
    this.priorityDays = const {},
    super.key,
  });
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;
  final Set<DateTime> busyDays;
  final Set<DateTime> priorityDays;

  @override
  Widget build(BuildContext context) {
    final start = TaskDates.startOfWeek(selected);
    final days = [for (var i = 0; i < 7; i++) TaskDates.addDays(start, i)];
    return Row(
      children: [
        for (final (index, day) in days.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _DayCell(
              day: day,
              selected: TaskDates.daysBetween(day, selected) == 0,
              isToday: TaskDates.daysBetween(day, today) == 0,
              marker: priorityDays.contains(day)
                  ? AppColors.categoryFour
                  : busyDays.contains(day)
                  ? AppColors.border
                  : null,
              onTap: () => onSelected(day),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.marker,
    required this.onTap,
  });
  final DateTime day;
  final bool selected;
  final bool isToday;
  final Color? marker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: [
      '${TaskStrings.weekdayLong(day)} ${day.day}',
      if (isToday) TaskStrings.todayLabel,
    ].join(', '),
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.neutralStrong : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: selected ? null : Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              TaskStrings.weekdayLetter(day),
              style: AppTypography.caption.copyWith(
                color: selected ? AppColors.inverse : AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: AppTypography.labelLarge.copyWith(
                color: selected ? AppColors.inverse : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: marker == null
                    ? Colors.transparent
                    : selected
                    ? AppColors.inverse
                    : marker,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class TaskTimelineRow extends StatelessWidget {
  const TaskTimelineRow({
    required this.task,
    required this.tone,
    required this.today,
    required this.myUserId,
    required this.connected,
    required this.onOpen,
    this.onTake,
    this.onComplete,
    super.key,
  });
  final HouseholdTask task;
  final TaskTone tone;
  final DateTime today;
  final String myUserId;
  final bool connected;
  final VoidCallback onOpen;
  final VoidCallback? onTake;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final relative = !task.dueDate.isBefore(today)
        ? null
        : TaskStrings.relativeDay(task.dueDate, today).toLowerCase();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 62,
            child: Padding(
              padding: const EdgeInsets.only(top: 16, right: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (TaskStrings.timeRange(task.dueTime) case final range?)
                    Text(
                      range,
                      style: AppTypography.dataBody.copyWith(
                        height: 16 / 13,
                        color: tone.accent,
                      ),
                    ),
                  if (relative != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      relative,
                      textAlign: TextAlign.right,
                      style: AppTypography.caption,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 8,
            child: Padding(
              padding: const EdgeInsets.only(top: 19),
              child: Column(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone.dot,
                    ),
                  ),
                  if (connected)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: connected ? 14 : 4),
              child: TaskListCard(
                task: task,
                tone: tone,
                myUserId: myUserId,
                onOpen: onOpen,
                onTake: onTake,
                onComplete: onComplete,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TaskListCard extends StatelessWidget {
  const TaskListCard({
    required this.task,
    required this.tone,
    required this.myUserId,
    required this.onOpen,
    this.onTake,
    this.onComplete,
    super.key,
  });
  final HouseholdTask task;
  final TaskTone tone;
  final String myUserId;
  final VoidCallback onOpen;
  final VoidCallback? onTake;
  final VoidCallback? onComplete;

  static const _radius = 16.0;

  StatusTag? get _tag => switch (tone) {
    TaskTone.overdue => const StatusTag(
      label: TaskStrings.overdueTag,
      tone: TagTone.danger,
      icon: AppIcons.alert,
    ),
    TaskTone.next => const StatusTag(
      label: TaskStrings.upcomingTag,
      tone: TagTone.warning,
    ),
    TaskTone.free => const StatusTag(
      label: TaskStrings.unassignedTag,
      tone: TagTone.neutral,
    ),
    TaskTone.upcoming ||
    TaskTone.today when task.priority == TaskPriority.high => StatusTag(
      label: TaskStrings.priorityLabel(TaskPriority.high),
      tone: TagTone.priority,
    ),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final tint = tone.tint;
    final completed = tone == TaskTone.completed;
    final tag = _tag;
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        gradient: tint == null
            ? null
            : LinearGradient(
                colors: [tint, AppColors.surface, AppColors.surface],
                stops: const [0, 0.34, 1],
              ),
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: tint == null
            ? null
            : const [
                BoxShadow(
                  offset: Offset(0, 1),
                  blurRadius: 2,
                  color: Color(0x0F2A2419),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ?tag,
              const Spacer(),
              ..._meta(),
              const SizedBox(width: 8),
              _people(),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            task.title,
            style: AppTypography.titleMedium.copyWith(
              color: completed ? AppColors.textTertiary : AppColors.textPrimary,
              decoration: completed ? TextDecoration.lineThrough : null,
              decorationColor: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${TaskStrings.duration(task.estimatedDurationMinutes)}'
                  '  •  ${task.categoryName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _control(),
            ],
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      label: [
        task.title,
        if (tag != null) tag.label,
        TaskStrings.duration(task.estimatedDurationMinutes),
        task.categoryName,
      ].join('. '),
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpen,
          child: tint == null
              ? DashedOutline(
                  color: AppColors.border,
                  radius: _radius,
                  child: card,
                )
              : card,
        ),
      ),
    );
  }

  List<Widget> _meta() {
    final label = task.origin == TaskOrigin.routine
        ? TaskStrings.routine
        : task.kind == TaskKind.shared
        ? TaskStrings.shared
        : null;
    if (label == null) return const [];
    return [
      const SizedBox(width: 8),
      const AppIcon(AppIcons.repeat, size: 14, color: AppColors.iconTertiary),
      const SizedBox(width: 4),
      Text(label, style: AppTypography.caption),
    ];
  }

  Widget _people() {
    final people = task.assignees;
    if (people.isEmpty) {
      return DashedOutline(
        color: AppColors.border,
        radius: 13,
        child: const SizedBox.square(
          dimension: 26,
          child: Center(
            child: AppIcon(
              AppIcons.plus,
              size: 13,
              color: AppColors.iconTertiary,
            ),
          ),
        ),
      );
    }
    final shown = people.take(3).toList();
    return SizedBox(
      width: 26.0 + (shown.length - 1) * 18,
      height: 26,
      child: Stack(
        children: [
          for (final (index, person) in shown.indexed)
            Positioned(
              left: index * 18.0,
              child: PersonAvatar(person: person),
            ),
        ],
      ),
    );
  }

  Widget _control() {
    if (tone == TaskTone.completed) {
      return Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.successSurface,
          shape: BoxShape.circle,
        ),
        child: const AppIcon(
          AppIcons.check,
          size: 15,
          color: AppColors.inverse,
        ),
      );
    }
    final mine = task.participationOf(myUserId);
    if (mine != null && !mine.isCompleted && onComplete != null) {
      return Semantics(
        button: true,
        label: '${TaskStrings.complete}: ${task.title}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onComplete,
          child: SizedBox(
            width: 44,
            height: 26,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderStrong, width: 1.4),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (mine == null && task.hasFreeParticipation && onTake != null) {
      return _TakeButton(onPressed: onTake!);
    }
    return const SizedBox(height: 26);
  }
}

class _TakeButton extends StatelessWidget {
  const _TakeButton({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: TaskStrings.take,
    excludeSemantics: true,
    child: Material(
      color: AppColors.brand,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          alignment: Alignment.center,
          child: Text(
            TaskStrings.take,
            style: AppTypography.labelLarge.copyWith(color: AppColors.inverse),
          ),
        ),
      ),
    ),
  );
}
