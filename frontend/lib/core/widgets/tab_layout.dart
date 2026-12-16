import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../session/session_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import 'app_scaffold.dart';
import 'app_tab_bar.dart';
import 'avatar_circle.dart';

class TabLayout extends ConsumerWidget {
  const TabLayout({
    required this.tab,
    required this.title,
    required this.child,
    this.actions = const [],
    this.alerts = const {},
    this.headerBottom,
    this.floatingAction,
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 4, 20, 28),
    super.key,
  });
  final AppTab tab;
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Set<AppTab> alerts;
  final Widget? headerBottom;
  final Widget? floatingAction;
  final EdgeInsets bodyPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider.select((v) => v.user));
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bodyPadding: bodyPadding,
      floatingAction: floatingAction,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                ),
                for (final action in actions) ...[
                  const SizedBox(width: 10),
                  action,
                ],
                if (user != null) ...[
                  const SizedBox(width: 10),
                  AvatarCircle(
                    avatar: user.avatar,
                    name: user.name,
                    size: 44,
                    borderWidth: 2,
                    shadows: AppShadows.headerAvatar,
                    semanticLabel: AppStrings.myProfile,
                  ),
                ],
              ],
            ),
            if (headerBottom != null) ...[
              const SizedBox(height: 12),
              headerBottom!,
            ],
          ],
        ),
      ),
      bottomBar: AppTabBar(current: tab, alerts: alerts),
      child: child,
    );
  }
}

class TabPlaceholder extends StatelessWidget {
  const TabPlaceholder({required this.tab, super.key});
  final AppTab tab;
  @override
  Widget build(BuildContext context) => TabLayout(
    tab: tab,
    title: tab.label,
    child: Text(
      AppStrings.foundation,
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
    ),
  );
}
