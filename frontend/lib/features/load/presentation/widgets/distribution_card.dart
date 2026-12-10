import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/load_distribution.dart';
import '../load_strings.dart';
import '../member_colors.dart';

class DistributionCard extends StatelessWidget {
  const DistributionCard({required this.distribution, this.footer, super.key});
  final LoadDistribution distribution;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final members = distribution.members;
    final configured = distribution.capacityStatus == CapacityStatus.configured;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LoadStrings.distribution,
                  style: AppTypography.cardTitle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                LoadStrings.duration(distribution.totalPlanned.durationMinutes),
                style: AppTypography.dataBody.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: _StackedBar(
              height: 18,
              radius: 5,
              segments: [
                for (final member in members)
                  (
                    memberColor(member.member.avatar),
                    distribution.plannedShareOf(member),
                  ),
              ],
            ),
          ),
          if (configured) ...[
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: _StackedBar(
                height: 6,
                radius: 3,
                opacity: 0.35,
                segments: [
                  for (final member in members)
                    (
                      memberColor(member.member.avatar),
                      (member.capacityPercent ?? 0).toDouble(),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (configured)
            const _Legend()
          else
            Text(
              LoadStrings.capacityMissing,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ?footer,
        ],
      ),
    );
  }
}

class _StackedBar extends StatelessWidget {
  const _StackedBar({
    required this.segments,
    required this.height,
    required this.radius,
    this.opacity = 1,
  });
  final List<(Color, double)> segments;
  final double height;
  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final segment in segments)
        if (segment.$2 > 0) segment,
    ];
    if (visible.isEmpty) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.chartTrack,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }
    return Row(
      children: [
        for (final (index, (color, share)) in visible.indexed) ...[
          if (index > 0) const SizedBox(width: 2),
          Expanded(
            flex: (share * 10).round().clamp(1, 1000),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: color.withValues(alpha: opacity),
                borderRadius: BorderRadius.circular(radius),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.caption.copyWith(
      color: AppColors.textSecondary,
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _item(
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.categoryOne,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Text(LoadStrings.actual, style: style),
        ),
        _item(
          Container(
            width: 10,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.categoryOne.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Text(LoadStrings.agreedCapacity, style: style),
        ),
      ],
    );
  }

  Widget _item(Widget swatch, Widget label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      swatch,
      const SizedBox(width: 8),
      Flexible(child: label),
    ],
  );
}
