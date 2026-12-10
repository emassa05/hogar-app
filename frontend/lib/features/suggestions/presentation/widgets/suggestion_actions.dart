import 'package:flutter/material.dart';

import '../../../../core/widgets/app_buttons.dart';
import '../suggestion_controller.dart';
import '../suggestion_strings.dart';

class SuggestionActions extends StatelessWidget {
  const SuggestionActions({
    required this.actions,
    required this.busy,
    required this.onAction,
    this.trailing,
    super.key,
  });
  final List<SuggestionAction> actions;
  final bool busy;
  final ValueChanged<SuggestionAction> onAction;
  final Widget? trailing;

  static String label(SuggestionAction action) => switch (action) {
    SuggestionAction.accept => SuggestionStrings.accept,
    SuggestionAction.decline => SuggestionStrings.decline,
    SuggestionAction.approve => SuggestionStrings.approve,
    SuggestionAction.dismiss => SuggestionStrings.dismiss,
  };

  @override
  Widget build(BuildContext context) {
    final primary = actions
        .where(
          (action) =>
              action == SuggestionAction.accept ||
              action == SuggestionAction.approve,
        )
        .firstOrNull;
    final secondary = [
      for (final action in actions)
        if (action != primary) action,
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (primary != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 140),
            child: IntrinsicWidth(
              child: PrimaryButton(
                label: label(primary),
                compact: true,
                loading: busy,
                onPressed: () => onAction(primary),
              ),
            ),
          ),
        for (final action in secondary)
          IntrinsicWidth(
            child: SecondaryButton(
              label: label(action),
              onPressed: busy ? null : () => onAction(action),
            ),
          ),
        ?trailing,
      ],
    );
  }
}
