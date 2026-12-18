import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/suggestion_entities.dart';
import '../suggestion_controller.dart';
import '../suggestion_strings.dart';
import 'suggestion_actions.dart';

AppIcons factorIcon(String code) => switch (code) {
  'over_capacity' || 'under_capacity' => AppIcons.balance,
  'availability_match' => AppIcons.clock,
  'preference_match' => AppIcons.heart,
  'recent_history' => AppIcons.refresh,
  'accumulated_load' => AppIcons.alert,
  _ => AppIcons.info,
};

class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    required this.index,
    required this.suggestion,
    required this.board,
    required this.onAction,
    required this.onOpen,
    super.key,
  });
  final int index;
  final Suggestion suggestion;
  final SuggestionBoard board;
  final ValueChanged<SuggestionAction> onAction;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final actions = board.actionsFor(suggestion);
    final waiting = suggestion.status == SuggestionStatus.pendingApproval
        ? SuggestionStrings.awaitingApproval
        : SuggestionStrings.awaiting(suggestion.awaiting);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.borderDiscover),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.discoverSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$index',
                    textScaler: TextScaler.noScaling,
                    style: AppTypography.dataSmall.copyWith(
                      color: AppColors.categorySixText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        SuggestionStrings.headline(suggestion),
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    for (final change in suggestion.changes) ...[
                      const SizedBox(height: 3),
                      Text(
                        SuggestionStrings.change(change),
                        style: AppTypography.dataSmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (suggestion.factors.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.sunken,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    SuggestionStrings.why,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  for (final factor in suggestion.factors) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: AppIcon(
                            factorIcon(factor.code),
                            size: 16,
                            color: AppColors.iconDiscover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            factor.description,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (actions.isEmpty)
            Text(
              waiting,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          SuggestionActions(
            actions: actions,
            busy: board.busyId == suggestion.id,
            onAction: onAction,
            trailing: _OpenButton(onTap: onOpen),
          ),
        ],
      ),
    );
  }
}

class _OpenButton extends StatelessWidget {
  const _OpenButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: SuggestionStrings.open,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: AppColors.border),
        ),
        child: const AppIcon(
          AppIcons.chevronRight,
          size: 20,
          color: AppColors.iconPrimary,
        ),
      ),
    ),
  );
}
