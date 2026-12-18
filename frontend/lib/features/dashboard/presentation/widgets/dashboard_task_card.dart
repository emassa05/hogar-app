import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../tasks/presentation/task_strings.dart';
import '../../domain/dashboard_entities.dart';
import '../dashboard_strings.dart';

enum TaskCardTone { overdue, current, today, available }

class DashboardTaskCard extends StatelessWidget {
  const DashboardTaskCard({
    required this.task,
    required this.tone,
    required this.today,
    required this.onTap,
    this.onTake,
    super.key,
  });
  final DashboardTask task;
  final TaskCardTone tone;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback? onTake;

  bool get _current => tone == TaskCardTone.current;

  Color get _tint => switch (tone) {
    TaskCardTone.overdue => const Color(0xFFFDE1E1),
    TaskCardTone.today => const Color(0xFFD9F6E5),
    TaskCardTone.current || TaskCardTone.available => const Color(0xFFFFEFC7),
  };

  (AppIcons, Color) get _category => switch (task.categoryKey) {
    'maintenance' => (AppIcons.wrench, AppColors.iconDiscover),
    'cleaning' || 'laundry' => (AppIcons.sparkles, AppColors.iconSuccess),
    'food' => (AppIcons.food, AppColors.iconWarning),
    _ => (AppIcons.template, AppColors.iconSecondary),
  };

  String get _distribution => tone == TaskCardTone.available
      ? DashboardStrings.unassigned
      : task.kind == TaskKind.shared
      ? DashboardStrings.shared
      : switch (task.origin) {
          TaskOrigin.routine => DashboardStrings.routine,
          TaskOrigin.unplanned => DashboardStrings.unplanned,
          TaskOrigin.manual || TaskOrigin.template => DashboardStrings.single,
        };

  (Color, Color, Color?, AppIcons) get _chip => switch (tone) {
    TaskCardTone.overdue => (
      const Color(0xFFFCDFDF),
      AppColors.danger,
      null,
      AppIcons.alertCircle,
    ),
    TaskCardTone.current => (
      const Color(0xFFE0E5FD),
      AppColors.brand,
      null,
      AppIcons.clock,
    ),
    TaskCardTone.today || TaskCardTone.available => (
      AppColors.surface.withValues(alpha: 0.9),
      AppColors.textSecondary,
      AppColors.borderSubtle,
      AppIcons.clock,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (categoryIcon, categoryColor) = _category;
    final (chipBackground, chipForeground, chipBorder, chipIcon) = _chip;
    final due = DashboardStrings.due(task.dueDate, task.dueTime, today);
    final duration = DashboardStrings.duration(task.estimatedDurationMinutes);
    final radius = _current ? AppRadius.extraLarge : 18.0;
    final badge = _current ? 40.0 : 32.0;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        gradient: LinearGradient(
          colors: [_tint, _tint.withValues(alpha: 0)],
          stops: const [0, 0.62],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 8,
            color: Color(0x0D1E1A5E),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          excludeFromSemantics: true,
          child: Padding(
            padding: EdgeInsets.all(_current ? 18 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  container: true,
                  button: true,
                  onTap: onTap,
                  excludeSemantics: true,
                  label: [
                    task.title,
                    task.categoryName,
                    _distribution,
                    duration,
                    due,
                  ].join('. '),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: _current
                                  ? AppTypography.titleLarge
                                  : AppTypography.cardTitle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: badge,
                            height: badge,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: AppIcon(
                              categoryIcon,
                              size: _current ? 20 : 17,
                              color: categoryColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: _current ? 7 : 6),
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        children: [
                          _Detail(
                            icon: tone == TaskCardTone.available
                                ? AppIcons.unassigned
                                : AppIcons.repeat,
                            label: _distribution,
                            style: AppTypography.bodyMedium.copyWith(
                              height: 18 / 14,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          _Detail(
                            icon: AppIcons.timer,
                            label: duration,
                            style: AppTypography.dataBody.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: _current ? 10 : 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(8, 4, 9, 4),
                          decoration: BoxDecoration(
                            color: chipBackground,
                            borderRadius: BorderRadius.circular(9),
                            border: chipBorder == null
                                ? null
                                : Border.all(color: chipBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                chipIcon,
                                size: 15,
                                color: chipForeground,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  due,
                                  style: AppTypography.dataBody.copyWith(
                                    height: 16 / 13,
                                    color: chipForeground,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTake != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    container: true,
                    button: true,
                    label: TaskStrings.take,
                    excludeSemantics: true,
                    onTap: onTake,
                    child: PrimaryButton(
                      label: TaskStrings.take,
                      compact: true,
                      onPressed: onTake,
                    ),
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

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label, required this.style});
  final AppIcons icon;
  final String label;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, size: 16, color: AppColors.iconTertiary),
      const SizedBox(width: 6),
      Flexible(child: Text(label, style: style)),
    ],
  );
}
