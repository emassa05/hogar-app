import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../templates/domain/template_entities.dart';
import '../../domain/load_distribution.dart';
import '../../domain/load_statistics.dart';
import '../load_strings.dart';
import '../member_colors.dart';

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _Column extends StatelessWidget {
  const _Column({required this.bar, required this.label, this.labelColor});
  final Widget bar;
  final String label;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          bar,
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: AppTypography.caption.copyWith(
              color: labelColor ?? AppColors.textTertiary,
            ),
          ),
        ],
      ),
    ),
  );
}

class DistributionHistoryCard extends StatelessWidget {
  const DistributionHistoryCard({
    required this.statistics,
    required this.period,
    super.key,
  });
  final LoadStatistics statistics;
  final LoadPeriod period;

  static const _height = 130.0;

  @override
  Widget build(BuildContext context) {
    final series = statistics.series;
    final peak = series.fold<int>(
      1,
      (max, point) => point.plannedMinutes > max ? point.plannedMinutes : max,
    );
    return _ChartCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                LoadStrings.distributionBy(period),
                style: AppTypography.cardTitle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              LoadStrings.latest(period, series.length),
              style: AppTypography.dataSmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: SizedBox(
            height: _height + 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (index, point) in series.indexed)
                  _Column(
                    label: LoadStrings.pointLabel(
                      period,
                      point.start,
                      index == series.length - 1,
                    ),
                    labelColor: index == series.length - 1
                        ? AppColors.textPrimary
                        : null,
                    bar: Column(
                      children: [
                        for (final member in point.members)
                          if (member.planned.durationMinutes > 0)
                            Container(
                              height:
                                  _height *
                                  member.planned.durationMinutes /
                                  peak,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: memberColor(member.member.avatar),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Legend(members: [for (final m in statistics.members) m.member]),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.members});
  final List<UserReference> members;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 6,
    children: [
      for (final member in members)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: memberColor(member.avatar),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              member.displayName.split(' ').first,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
    ],
  );
}

class ImbalanceHistoryCard extends StatelessWidget {
  const ImbalanceHistoryCard({
    required this.series,
    required this.period,
    required this.threshold,
    super.key,
  });
  final List<StatisticsPoint> series;
  final LoadPeriod period;
  final int? threshold;

  static const _height = 70.0;

  @override
  Widget build(BuildContext context) {
    final values = [for (final point in series) point.imbalance?.round()];
    final peak = values.fold<int>(
      threshold ?? 1,
      (max, value) => value != null && value > max ? value : max,
    );
    bool above(int? value) =>
        value != null && threshold != null && value > threshold!;
    final streak = values.reversed.takeWhile(above).length;
    return _ChartCard(
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: _height + 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final value in values)
                  _Column(
                    label: value == null ? '–' : '$value',
                    labelColor: above(value) ? AppColors.danger : null,
                    bar: Container(
                      height: value == null
                          ? 0
                          : (_height * value / peak).clamp(4.0, _height),
                      decoration: BoxDecoration(
                        color: above(value)
                            ? AppColors.categoryFour
                            : AppColors.categoryTwo,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (threshold != null) ...[
          const SizedBox(height: 12),
          Text(
            [
              LoadStrings.threshold(threshold!),
              if (streak > 0) LoadStrings.aboveThreshold(period, streak),
            ].join(' '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
