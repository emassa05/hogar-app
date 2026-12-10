import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/dashboard_entities.dart';
import '../dashboard_strings.dart';

class MyLoadCard extends StatelessWidget {
  const MyLoadCard({required this.dashboard, required this.onTap, super.key});
  final Dashboard dashboard;
  final VoidCallback onTap;

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A2FB8), Color(0xFF4F46E5), Color(0xFF7C5CF0)],
    stops: [0, 0.46, 0.83],
  );
  static const _shadows = [
    BoxShadow(offset: Offset(0, 12), blurRadius: 28, color: Color(0x4D4338CA)),
    BoxShadow(offset: Offset(0, 2), blurRadius: 4, color: Color(0x264338CA)),
  ];
  static const _agreed = Color(0xFFFFD489);

  @override
  Widget build(BuildContext context) {
    final planned = dashboard.planned;
    final completed = dashboard.completed;
    final progress = planned.durationMinutes == 0
        ? 0.0
        : (completed.durationMinutes / planned.durationMinutes).clamp(0.0, 1.0);
    final capacity = dashboard.capacityPercent;
    final white = AppColors.inverse;
    return Semantics(
      button: true,
      label: [
        DashboardStrings.myWeek,
        '${DashboardStrings.duration(planned.durationMinutes)} ${DashboardStrings.plannedThisWeek.replaceAll('\n', ' ')}',
        DashboardStrings.progress(
          DashboardStrings.duration(completed.durationMinutes),
          completed.occurrenceCount,
          planned.occurrenceCount,
        ),
        if (capacity != null) DashboardStrings.agreed(capacity),
        DashboardStrings.seeDetail,
      ].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.circular(AppRadius.extraLarge),
            boxShadow: _shadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DashboardStrings.myWeek,
                      style: AppTypography.labelLarge.copyWith(
                        fontSize: 13,
                        color: white.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      DashboardStrings.seeDetail,
                      textAlign: TextAlign.end,
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: white,
                      ),
                    ),
                  ),
                  AppIcon(AppIcons.chevronRight, size: 14, color: white),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        DashboardStrings.duration(planned.durationMinutes),
                        style: AppTypography.hero.copyWith(
                          fontSize: 46,
                          height: 48 / 46,
                          letterSpacing: -1.38,
                          color: white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      DashboardStrings.plannedThisWeek,
                      style: AppTypography.bodySmall.copyWith(
                        height: 17 / 13,
                        color: white.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  color: white,
                  backgroundColor: white.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DashboardStrings.progress(
                        DashboardStrings.duration(completed.durationMinutes),
                        completed.occurrenceCount,
                        planned.occurrenceCount,
                      ),
                      style: AppTypography.dataSmall.copyWith(
                        color: white.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  if (capacity != null) ...[
                    Container(
                      width: 3,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _agreed,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        DashboardStrings.agreed(capacity),
                        style: AppTypography.labelMedium.copyWith(
                          letterSpacing: 0,
                          color: white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
