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
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../../domain/load_breakdown.dart';
import '../../domain/load_distribution.dart';
import '../../domain/load_figures.dart';
import '../load_providers.dart';
import '../load_strings.dart';
import '../member_colors.dart';

const _heaviestShown = 5;

class LoadBreakdownScreen extends ConsumerWidget {
  const LoadBreakdownScreen({required this.userId, super.key});
  final String userId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.load);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distribution = ref.watch(selectedLoadProvider);
    final breakdown = ref.watch(memberLoadBreakdownProvider(userId));
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bottomBar: const AppTabBar(current: AppTab.load),
      header: StepHeader(
        title: LoadStrings.howItWorks,
        onBack: () => _back(context),
        trailing: HeaderIconButton(
          icon: AppIcons.info,
          tooltip: LoadStrings.formulaTooltip,
          onPressed: () =>
              showTaskSheet<void>(context, (_) => const _FormulaSheet()),
        ),
      ),
      child: AsyncContent<MemberLoadBreakdown?>(
        value: breakdown,
        onRetry: () => ref.invalidate(memberLoadBreakdownProvider(userId)),
        builder: (breakdown) {
          final load = distribution.valueOrNull;
          final member = load?.members
              .where((item) => item.member.userId == userId)
              .firstOrNull;
          if (breakdown == null || load == null || member == null) {
            return const SizedBox.shrink();
          }
          return LoadBreakdownContent(
            distribution: load,
            member: member,
            breakdown: breakdown,
          );
        },
      ),
    );
  }
}

class LoadBreakdownContent extends StatelessWidget {
  const LoadBreakdownContent({
    required this.distribution,
    required this.member,
    required this.breakdown,
    super.key,
  });
  final LoadDistribution distribution;
  final MemberLoad member;
  final MemberLoadBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final heaviest = breakdown.heaviest.take(_heaviestShown).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LevelCard(distribution: distribution, member: member),
        const SizedBox(height: 16),
        _FactorsCard(
          member: member.planned,
          household: distribution.totalPlanned,
          breakdown: breakdown,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 12),
          child: SectionLabel(
            label: LoadStrings.heaviest,
            count: breakdown.items.length,
          ),
        ),
        if (heaviest.isEmpty)
          Text(
            LoadStrings.noPlannedTasks,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        for (final (index, item) in heaviest.indexed) ...[
          if (index > 0) const SizedBox(height: 10),
          _HeavyTaskTile(item: item, breakdown: breakdown),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children, required this.padding, this.gap = 8});
  final List<Widget> children;
  final double padding;
  final double gap;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          child,
        ],
      ],
    ),
  );
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.distribution, required this.member});
  final LoadDistribution distribution;
  final MemberLoad member;

  @override
  Widget build(BuildContext context) {
    final name = member.member.displayName;
    final share = distribution.plannedShareOf(member);
    final capacity = member.capacityPercent;
    final threshold = distribution.imbalanceThresholdPercent;
    final deviation = member.deviationPoints;
    final comparable =
        capacity != null && threshold != null && deviation != null;
    return _Card(
      padding: 14,
      children: [
        Text(
          LoadStrings.indexOf(
            name,
            LoadStrings.range(
              distribution.period,
              distribution.start,
              distribution.end,
            ),
          ),
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        if (comparable) ...[
          _DeviationScale(deviation: deviation, threshold: threshold),
          Row(
            children: [
              Expanded(
                child: Text(
                  LoadStrings.below,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  LoadStrings.inRangeOf(threshold),
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  LoadStrings.above,
                  textAlign: TextAlign.right,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ],
        Text(
          comparable
              ? LoadStrings.shareSummary(
                  name,
                  share,
                  capacity,
                  deviation,
                  member.isImbalanced ?? false,
                )
              : LoadStrings.shareOnly(name, share),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (!comparable)
          Text(LoadStrings.noCapacityModel, style: AppTypography.caption),
      ],
    );
  }
}

class _DeviationScale extends StatelessWidget {
  const _DeviationScale({required this.deviation, required this.threshold});
  final double deviation;
  final int threshold;

  Widget _segment(Color color, int flex) => Expanded(
    flex: flex,
    child: Container(
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final span = threshold == 0 ? 1.0 : threshold * 4.0;
        final position = ((deviation + span / 2) / span).clamp(0.0, 1.0);
        final width = constraints.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                _segment(AppColors.iconWarning, 1),
                const SizedBox(width: 3),
                _segment(AppColors.successSurface, 2),
                const SizedBox(width: 3),
                _segment(AppColors.iconDanger, 1),
              ],
            ),
            Positioned(
              left: (width * position - 1.5).clamp(0.0, width - 3),
              top: 0,
              bottom: 0,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

typedef _Factor = ({String name, double? percent, String detail});

class _FactorsCard extends StatelessWidget {
  const _FactorsCard({
    required this.member,
    required this.household,
    required this.breakdown,
  });
  final LoadFigures member;
  final LoadFigures household;
  final MemberLoadBreakdown breakdown;

  static double? _share(int part, int total) =>
      total == 0 ? null : part * 100 / total;

  List<_Factor> get _factors => [
    (
      name: LoadStrings.durationFactor,
      percent: _share(member.durationMinutes, household.durationMinutes),
      detail: LoadStrings.ofTotal(
        LoadStrings.duration(member.durationMinutes),
        LoadStrings.duration(household.durationMinutes),
      ),
    ),
    (
      name: LoadStrings.effortFactor,
      percent: _share(member.effortPoints, household.effortPoints),
      detail: breakdown.averageEffort == null
          ? '—'
          : LoadStrings.average(breakdown.averageEffort!),
    ),
    (
      name: LoadStrings.frequencyFactor,
      percent: _share(member.occurrenceCount, household.occurrenceCount),
      detail: LoadStrings.occurrences(
        member.occurrenceCount,
        household.occurrenceCount,
      ),
    ),
    (
      name: LoadStrings.mentalFactor,
      percent: _share(member.mentalLoadPoints, household.mentalLoadPoints),
      detail: breakdown.averageMentalLoad == null
          ? '—'
          : LoadStrings.average(breakdown.averageMentalLoad!),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final factors = _factors;
    final top = factors
        .where((factor) => factor.percent != null)
        .fold<_Factor?>(
          null,
          (best, factor) =>
              best == null || factor.percent! > best.percent! ? factor : best,
        );
    return _Card(
      padding: 16,
      gap: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    LoadStrings.howItWorks,
                    style: AppTypography.cardTitle.copyWith(fontSize: 15),
                  ),
                ),
                const Text(
                  LoadStrings.factorsCount,
                  style: AppTypography.dataSmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(LoadStrings.formula, style: AppTypography.dataSmall),
          ],
        ),
        for (final factor in factors) _FactorRow(factor: factor),
        if (top != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.discoverSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppIcon(
                  AppIcons.brain,
                  size: 18,
                  color: AppColors.iconDiscover,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    LoadStrings.topFactor(top.name, top.percent!),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FactorRow extends StatelessWidget {
  const _FactorRow({required this.factor});
  final _Factor factor;

  @override
  Widget build(BuildContext context) {
    final percent = factor.percent;
    return Semantics(
      container: true,
      label: [
        factor.name,
        if (percent != null) '${percent.round()} % ${LoadStrings.ofHousehold}',
        factor.detail,
      ].join('. '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  factor.name,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Text(
                LoadStrings.ofHousehold,
                style: AppTypography.dataSmall,
              ),
              const SizedBox(width: 8),
              Text(
                percent == null ? '—' : '${percent.round()} %',
                style: AppTypography.dataBody.copyWith(height: 16 / 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ((percent ?? 0) / 100).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.chartTrack,
              color: AppColors.categoryOne,
            ),
          ),
          const SizedBox(height: 6),
          Text(factor.detail, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _HeavyTaskTile extends StatelessWidget {
  const _HeavyTaskTile({required this.item, required this.breakdown});
  final LoadBreakdownItem item;
  final MemberLoadBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final member = breakdown.member;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          AvatarCircle(
            avatar: member.avatar,
            name: member.displayName,
            size: 28,
            borderWidth: 1.5,
            borderColor: memberColor(member.avatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  LoadStrings.itemDetail(item),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.sunken,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              LoadStrings.points(item.loadIndex),
              style: AppTypography.dataBody.copyWith(height: 16 / 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormulaSheet extends StatelessWidget {
  const _FormulaSheet();

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: LoadStrings.formulaTitle,
    closable: true,
    leading: Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.discoverSubtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const AppIcon(
        AppIcons.balance,
        size: 20,
        color: AppColors.iconDiscover,
      ),
    ),
    gap: 12,
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.sunken,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          LoadStrings.formula,
          textAlign: TextAlign.center,
          style: AppTypography.dataBody,
        ),
      ),
      for (final text in const [
        LoadStrings.formulaBody,
        LoadStrings.formulaFrequency,
        LoadStrings.formulaPriority,
      ])
        Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ],
  );
}
