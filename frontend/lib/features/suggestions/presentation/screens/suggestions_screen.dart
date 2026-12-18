import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/result/result_value.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../load/domain/load_distribution.dart';
import '../../../load/presentation/load_providers.dart';
import '../../data/suggestion_repository_impl.dart';
import '../../domain/suggestion_entities.dart';
import '../suggestion_controller.dart';
import '../suggestion_strings.dart';
import '../widgets/discover_banner.dart';
import '../widgets/suggestion_card.dart';

class SuggestionsScreen extends ConsumerWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(suggestionControllerProvider);
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bodyPadding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      header: StepHeader(
        title: SuggestionStrings.title,
        onBack: () =>
            context.canPop() ? context.pop() : context.goNamed(RouteNames.load),
      ),
      bottomBar: const AppTabBar(current: AppTab.load),
      child: AsyncContent(
        value: board,
        onRetry: () => ref.invalidate(suggestionControllerProvider),
        builder: (value) => value == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (value.items.isEmpty)
                    _EmptySuggestions(board: value)
                  else
                    _SuggestionList(board: value),
                  const _PreviousSuggestions(),
                ],
              ),
      ),
    );
  }
}

class _SuggestionList extends ConsumerWidget {
  const _SuggestionList({required this.board});
  final SuggestionBoard board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(suggestionControllerProvider.notifier);
    final items = board.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DiscoverBanner(
          title: SuggestionStrings.proposed(items.length),
          body: SuggestionStrings.detected(items.first.summary),
        ),
        if (board.error != null) ...[
          const SizedBox(height: 16),
          ErrorBanner(error: board.error!),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: SectionLabel(
            label: SuggestionStrings.oneByOne,
            count: items.length,
          ),
        ),
        for (final (index, suggestion) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SuggestionCard(
              index: index + 1,
              suggestion: suggestion,
              board: board,
              onAction: (action) =>
                  unawaited(controller.perform(suggestion, action)),
              onOpen: () => context.pushNamed(
                RouteNames.suggestionDetail,
                pathParameters: {'suggestionId': suggestion.id},
              ),
            ),
          ),
        const SizedBox(height: 16),
        const InfoBanner(message: SuggestionStrings.footer),
      ],
    );
  }
}

class _EmptySuggestions extends ConsumerWidget {
  const _EmptySuggestions({required this.board});
  final SuggestionBoard board;

  static int? _imbalance(LoadDistribution? load) {
    if (load == null) return null;
    final deviations = [
      for (final member in load.members)
        if (member.deviationPoints != null) member.deviationPoints!.abs(),
    ];
    if (deviations.isEmpty) return null;
    return deviations.reduce((a, b) => a > b ? a : b).round();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final load = ref.watch(currentWeekLoadProvider).valueOrNull;
    final active = board.generationStatus == GenerationStatus.active;
    final imbalance = active ? _imbalance(load) : null;
    final imbalanced = load?.isImbalanced ?? false;
    final balanced = active && load != null && !imbalanced;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (board.error != null) ...[
          ErrorBanner(error: board.error!),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.extraLarge),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            children: [
              Semantics(
                header: true,
                child: Text(
                  balanced
                      ? SuggestionStrings.balancedTitle
                      : active
                      ? SuggestionStrings.noProposalsTitle
                      : SuggestionStrings.inactiveTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
              ),
              if (!active || load != null) ...[
                const SizedBox(height: 12),
                Text(
                  switch (board.generationStatus) {
                    GenerationStatus.active =>
                      imbalanced
                          ? SuggestionStrings.stillImbalanced
                          : SuggestionStrings.balancedBody(
                              load?.imbalanceThresholdPercent,
                            ),
                    GenerationStatus.capacityNotConfigured =>
                      SuggestionStrings.capacityMissing,
                    GenerationStatus.thresholdNotConfigured =>
                      SuggestionStrings.thresholdMissing,
                  },
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium,
                ),
              ],
              if (imbalance != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: imbalanced
                        ? AppColors.warningSubtle
                        : AppColors.successSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    SuggestionStrings.currentImbalance(imbalance),
                    style: AppTypography.labelSmall.copyWith(
                      color: imbalanced ? AppColors.warning : AppColors.success,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final _previousSuggestionsProvider = FutureProvider.autoDispose((ref) async {
  final user = ref.watch(
    sessionControllerProvider.select((session) => session.user),
  );
  final id = user?.activeHouseholdId;
  if (id == null) return const <Suggestion>[];
  ref.watch(
    suggestionControllerProvider.select((state) => state.valueOrNull?.items),
  );
  final page =
      (await ref
              .watch(suggestionRepositoryProvider)
              .list(
                id,
                statuses: const [
                  SuggestionStatus.approved,
                  SuggestionStatus.rejected,
                  SuggestionStatus.dismissed,
                  SuggestionStatus.obsolete,
                ],
              ))
          .valueOrThrow;
  return page.items.where((item) => !item.isOpen).toList();
});

class _PreviousSuggestions extends ConsumerWidget {
  const _PreviousSuggestions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_previousSuggestionsProvider).asData?.value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const SectionLabel(label: SuggestionStrings.previous),
        for (final item in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.summary),
            subtitle: Text(SuggestionStrings.outcomes[item.status]!),
          ),
      ],
    );
  }
}
