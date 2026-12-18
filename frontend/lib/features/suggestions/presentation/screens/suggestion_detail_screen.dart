import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../../templates/domain/template_entities.dart';
import '../../domain/suggestion_entities.dart';
import '../suggestion_controller.dart';
import '../suggestion_strings.dart';
import '../widgets/suggestion_actions.dart';
import '../widgets/suggestion_card.dart';

class SuggestionDetailScreen extends ConsumerWidget {
  const SuggestionDetailScreen({required this.suggestionId, super.key});
  final String suggestionId;

  void _back(BuildContext context) => context.canPop()
      ? context.pop()
      : context.goNamed(RouteNames.suggestions);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(suggestionControllerProvider);
    final value = board.valueOrNull;
    final suggestion = value?.byId(suggestionId);
    final index = suggestion == null ? -1 : value!.items.indexOf(suggestion);
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bodyPadding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      header: StepHeader(
        title: index < 0
            ? SuggestionStrings.title
            : SuggestionStrings.position(index + 1, value!.items.length),
        onBack: () => _back(context),
      ),
      bottomBar: const AppTabBar(current: AppTab.load),
      child: AsyncContent(
        value: board,
        onRetry: () => ref.invalidate(suggestionControllerProvider),
        builder: (current) => suggestion == null || current == null
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  SuggestionStrings.gone,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              )
            : _SuggestionDetail(
                suggestion: suggestion,
                board: current,
                onAction: (action) async {
                  final done = await ref
                      .read(suggestionControllerProvider.notifier)
                      .perform(suggestion, action);
                  if (done && context.mounted) _back(context);
                },
              ),
      ),
    );
  }
}

class _SuggestionDetail extends StatelessWidget {
  const _SuggestionDetail({
    required this.suggestion,
    required this.board,
    required this.onAction,
  });
  final Suggestion suggestion;
  final SuggestionBoard board;
  final Future<void> Function(SuggestionAction) onAction;

  @override
  Widget build(BuildContext context) {
    final actions = board.actionsFor(suggestion);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          SuggestionStrings.suggested.toUpperCase(),
          style: AppTypography.overline.copyWith(
            color: AppColors.categorySixText,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            SuggestionStrings.headline(suggestion),
            style: AppTypography.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          suggestion.summary,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        for (final change in suggestion.changes) ...[
          const SizedBox(height: 16),
          _ChangeCard(change: change),
        ],
        if (suggestion.factors.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 12),
            child: SectionLabel(
              label: SuggestionStrings.factors,
              count: suggestion.factors.length,
            ),
          ),
          for (final factor in suggestion.factors)
            _Row(
              icon: factorIcon(factor.code),
              title: SuggestionStrings.factorLabel(factor.code),
              body: factor.description,
            ),
        ],
        if (suggestion.agreements.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 12),
            child: SectionLabel(label: SuggestionStrings.agreements),
          ),
          for (final agreement in suggestion.agreements)
            _Row(
              icon: switch (agreement.decision) {
                AgreementDecision.pending => AppIcons.clock,
                AgreementDecision.accepted => AppIcons.check,
                AgreementDecision.declined => AppIcons.ban,
              },
              title: agreement.member.displayName,
              body: SuggestionStrings.decision(agreement.decision),
            ),
        ],
        const SizedBox(height: 16),
        InfoBanner(message: SuggestionStrings.footnote(suggestion)),
        if (board.error != null) ...[
          const SizedBox(height: 16),
          ErrorBanner(error: board.error!),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 20),
          SuggestionActions(
            actions: actions,
            busy: board.busyId == suggestion.id,
            onAction: (action) => unawaited(onAction(action)),
          ),
        ],
      ],
    );
  }
}

class _ChangeCard extends StatelessWidget {
  const _ChangeCard({required this.change});
  final SuggestionChange change;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _Person(member: change.from)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: AppIcon(
                AppIcons.arrowRight,
                size: 18,
                color: AppColors.iconSecondary,
              ),
            ),
            Expanded(child: _Person(member: change.to)),
          ],
        ),
        const SizedBox(height: 14),
        Text(change.title, style: AppTypography.cardTitle),
        const SizedBox(height: 2),
        Text(
          SuggestionStrings.date(change.dueDate),
          style: AppTypography.dataSmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ],
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({required this.member});
  final UserReference member;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AvatarCircle(avatar: member.avatar, name: member.displayName, size: 36),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          SuggestionStrings.firstName(member.displayName),
          style: AppTypography.labelLarge,
        ),
      ),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.body});
  final AppIcons icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.discoverSubtle,
            borderRadius: BorderRadius.circular(10),
          ),
          child: AppIcon(icon, size: 16, color: AppColors.iconDiscover),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.labelLarge),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
