import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_strings.dart';
import '../router/route_names.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';

enum AppTab {
  home(AppStrings.home, AppIcons.home, RouteNames.home),
  tasks(AppStrings.tasks, AppIcons.tasks, RouteNames.tasks),
  load(AppStrings.load, AppIcons.balance, RouteNames.load),
  household(AppStrings.household, AppIcons.users, RouteNames.household);

  const AppTab(this.label, this.icon, this.routeName);
  final String label;
  final AppIcons icon;
  final String routeName;
}

class AppTabBar extends StatelessWidget {
  const AppTabBar({required this.current, this.alerts = const {}, super.key});
  final AppTab current;
  final Set<AppTab> alerts;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      boxShadow: AppShadows.bottomBar,
      border: Border(top: BorderSide(color: AppColors.borderSubtle)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Row(
          children: [
            for (final tab in AppTab.values)
              Expanded(
                child: _TabItem(
                  tab: tab,
                  selected: tab == current,
                  alert: alerts.contains(tab),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.alert,
  });
  final AppTab tab;
  final bool selected;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.brand : AppColors.textTertiary;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: selected ? null : () => context.goNamed(tab.routeName),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppIcon(
                      tab.icon,
                      size: 24,
                      color: selected
                          ? AppColors.brand
                          : AppColors.iconTertiary,
                    ),
                    if (alert)
                      Positioned(
                        right: -3,
                        top: -3,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.iconDanger,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.surface,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
