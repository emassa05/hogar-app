import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/step_header.dart';
import '../../domain/load_distribution.dart';
import '../../domain/load_statistics.dart';
import '../load_providers.dart';
import '../load_strings.dart';
import '../widgets/activity_section.dart';
import '../widgets/history_charts.dart';

class LoadHistoryScreen extends ConsumerWidget {
  const LoadHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(historyPeriodProvider);
    final history = ref.watch(loadHistoryProvider);
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bodyPadding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepHeader(
            title: LoadStrings.history,
            onBack: () => context.canPop()
                ? context.pop()
                : context.goNamed(RouteNames.load),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedTabs(
              values: LoadPeriod.values,
              selected: period,
              labelOf: LoadStrings.period,
              onSelected: ref.read(historyPeriodProvider.notifier).select,
            ),
          ),
        ],
      ),
      bottomBar: const AppTabBar(current: AppTab.load),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AsyncContent(
            value: history,
            onRetry: () => ref.invalidate(loadHistoryProvider),
            builder: (value) => value == null || value.series.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      LoadStrings.noHistory,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  )
                : _HistoryContent(statistics: value, period: period),
          ),
          const ActivitySection(),
        ],
      ),
    );
  }
}

class _HistoryContent extends ConsumerWidget {
  const _HistoryContent({required this.statistics, required this.period});
  final LoadStatistics statistics;
  final LoadPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threshold = ref
        .watch(currentWeekLoadProvider)
        .valueOrNull
        ?.imbalanceThresholdPercent;
    final current = statistics.series.last;
    final hasCapacity = statistics.series.any(
      (point) => point.imbalance != null,
    );
    Widget header(String label) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: SectionLabel(label: label),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DistributionHistoryCard(statistics: statistics, period: period),
        header(LoadStrings.inNumbers(period)),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (label, icon, color, background, value) in [
                  (
                    LoadStrings.completedCount,
                    AppIcons.check,
                    AppColors.iconSuccess,
                    AppColors.successSubtle,
                    current.count((m) => m.completedCount),
                  ),
                  (
                    LoadStrings.overdueCount,
                    AppIcons.alert,
                    AppColors.iconDanger,
                    AppColors.dangerSubtle,
                    current.count((m) => m.overdueCount),
                  ),
                  (
                    LoadStrings.reassignedCount,
                    AppIcons.swap,
                    AppColors.iconBrand,
                    AppColors.brandSubtle,
                    current.count((m) => m.reassignedCount),
                  ),
                  (
                    LoadStrings.unplannedCount,
                    AppIcons.hand,
                    AppColors.iconWarning,
                    AppColors.warningSubtle,
                    current.count((m) => m.unplannedCount),
                  ),
                ])
                  SizedBox(
                    width: width,
                    child: _NumberTile(
                      label: label,
                      icon: icon,
                      color: color,
                      background: background,
                      value: value,
                    ),
                  ),
              ],
            );
          },
        ),
        if (hasCapacity) ...[
          header(LoadStrings.evolution),
          ImbalanceHistoryCard(
            series: statistics.series,
            period: period,
            threshold: threshold,
          ),
        ],
      ],
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.value,
  });
  final String label;
  final AppIcons icon;
  final Color color;
  final Color background;
  final int value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AppIcon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: AppTypography.metric.copyWith(fontSize: 18, height: 22 / 18),
          ),
        ],
      ),
    ),
  );
}
