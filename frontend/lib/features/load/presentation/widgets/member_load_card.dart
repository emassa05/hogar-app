import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/section_label.dart';
import '../../domain/load_distribution.dart';
import '../load_strings.dart';
import '../member_colors.dart';

class MemberLoadCard extends StatelessWidget {
  const MemberLoadCard({
    required this.member,
    required this.share,
    this.onTap,
    super.key,
  });
  final MemberLoad member;
  final double share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = memberColor(member.member.avatar);
    final capacity = member.capacityPercent;
    final summary =
        '${LoadStrings.tasks(member.planned.taskCount)} · '
        '${LoadStrings.duration(member.planned.durationMinutes)}';
    final tag = _tag();
    return Semantics(
      container: true,
      button: onTap != null,
      label: [
        member.member.displayName,
        ?tag?.label,
        summary,
        LoadStrings.percent(share),
        if (capacity != null) LoadStrings.ofCapacity(capacity),
      ].join('. '),
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AvatarCircle(
                  avatar: member.member.avatar,
                  name: member.member.displayName,
                  size: 36,
                  borderWidth: 1.5,
                  borderColor: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            member.member.displayName,
                            style: AppTypography.cardTitle,
                          ),
                          ?tag,
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        summary,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _ShareBar(
                        color: color,
                        share: share,
                        capacity: capacity?.toDouble(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      LoadStrings.percent(share),
                      style: AppTypography.metric.copyWith(
                        fontSize: 18,
                        height: 22 / 18,
                      ),
                    ),
                    if (capacity != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        LoadStrings.ofCapacity(capacity),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppTag? _tag() {
    final deviation = member.deviationPoints;
    final imbalanced = member.isImbalanced;
    if (deviation == null || imbalanced == null) return null;
    if (!imbalanced) {
      return const AppTag(
        label: LoadStrings.inRange,
        background: AppColors.successSubtle,
        foreground: AppColors.success,
      );
    }
    return deviation > 0
        ? AppTag(
            label: LoadStrings.deviation(deviation),
            background: AppColors.dangerSubtle,
            foreground: AppColors.danger,
          )
        : AppTag(label: LoadStrings.deviation(deviation));
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.color,
    required this.share,
    required this.capacity,
  });
  final Color color;
  final double share;
  final double? capacity;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      double at(double percent) => width * (percent / 100).clamp(0.0, 1.0);
      return Container(
        height: 8,
        decoration: BoxDecoration(
          color: AppColors.chartTrack,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Stack(
          children: [
            Container(
              width: at(share),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            if (capacity != null)
              Positioned(
                left: (at(capacity!) - 1).clamp(0.0, width - 2),
                top: 0,
                bottom: 0,
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    color: AppColors.neutralStrong,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
