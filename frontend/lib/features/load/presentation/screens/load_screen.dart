import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/tab_layout.dart';
import '../../../suggestions/presentation/suggestion_controller.dart';
import '../../../suggestions/presentation/suggestion_strings.dart';
import '../../../suggestions/presentation/widgets/discover_banner.dart';
import '../../domain/load_distribution.dart';
import '../load_providers.dart';
import '../load_strings.dart';
import '../widgets/distribution_card.dart';
import '../widgets/member_load_card.dart';

class LoadScreen extends ConsumerWidget {
  const LoadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(loadSelectionProvider);
    final selection = ref.read(loadSelectionProvider.notifier);
    final distribution = ref.watch(selectedLoadProvider);
    final alert = ref.watch(currentWeekLoadProvider).valueOrNull?.isImbalanced;
    return TabLayout(
      tab: AppTab.load,
      title: AppStrings.load,
      alerts: {if (alert ?? false) AppTab.load},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedTabs(
            values: LoadPeriod.values,
            selected: query.period,
            labelOf: LoadStrings.period,
            onSelected: selection.select,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StepButton(
                icon: AppIcons.chevronLeft,
                label: LoadStrings.previous,
                onTap: () => selection.shift(-1),
              ),
              Expanded(
                child: Text(
                  distribution.valueOrNull == null
                      ? ''
                      : LoadStrings.range(
                          query.period,
                          distribution.value!.start,
                          distribution.value!.end,
                        ),
                  textAlign: TextAlign.center,
                  style: AppTypography.cardTitle,
                ),
              ),
              _StepButton(
                icon: AppIcons.chevronRight,
                label: LoadStrings.next,
                onTap: () => selection.shift(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AsyncContent(
            value: distribution,
            onRetry: () => ref.invalidate(selectedLoadProvider),
            builder: (value) => value == null
                ? const SizedBox.shrink()
                : _LoadContent(distribution: value),
          ),
        ],
      ),
    );
  }
}

class _LoadContent extends ConsumerWidget {
  const _LoadContent({required this.distribution});
  final LoadDistribution distribution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions =
        ref.watch(suggestionControllerProvider).valueOrNull?.items ?? const [];
    final myUserId = ref.watch(
      sessionControllerProvider.select((value) => value.user?.id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DistributionCard(
          distribution: distribution,
          footer: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Flexible(
                  flex: 4,
                  child: TextLinkButton(
                    label: LoadStrings.seeHistory,
                    onPressed: () => context.pushNamed(RouteNames.loadHistory),
                  ),
                ),
                if (myUserId != null &&
                    distribution.members.any(
                      (member) => member.member.userId == myUserId,
                    ))
                  Flexible(
                    flex: 5,
                    child: TextLinkButton(
                      label: LoadStrings.howItWorks,
                      onPressed: () => context.pushNamed(
                        RouteNames.loadBreakdown,
                        pathParameters: {'userId': myUserId},
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (suggestions.isEmpty)
          SecondaryButton(
            label: SuggestionStrings.title,
            leadingIcon: AppIcons.sparkle,
            onPressed: () => context.pushNamed(RouteNames.suggestions),
          )
        else
          DiscoverBanner(
            title: SuggestionStrings.toBalance(suggestions.length),
            body: suggestions.first.summary,
            onTap: () => context.pushNamed(RouteNames.suggestions),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: SectionLabel(
            label: LoadStrings.byMember,
            count: distribution.members.length,
          ),
        ),
        for (final member in distribution.members)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: MemberLoadCard(
              member: member,
              share: distribution.plannedShareOf(member),
              onTap: () => context.pushNamed(
                RouteNames.loadBreakdown,
                pathParameters: {'userId': member.member.userId},
              ),
            ),
          ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: AppIcon(icon, size: 18, color: AppColors.iconPrimary),
          ),
        ),
      ),
    ),
  );
}
