import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../load/presentation/member_colors.dart';
import '../../domain/task_entities.dart';
import '../task_category_visuals.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    required this.person,
    this.size = 26,
    this.outlined = true,
    super.key,
  });
  final TaskPerson person;
  final double size;
  final bool outlined;
  @override
  Widget build(BuildContext context) => AvatarCircle(
    avatar: person.avatar,
    name: person.displayName,
    size: size,
    borderWidth: outlined ? 1.3 : 0,
    borderColor: memberColor(person.avatar),
    semanticLabel: person.displayName,
  );
}

enum TagTone { danger, warning, neutral, success, brand, priority }

class StatusTag extends StatelessWidget {
  const StatusTag({
    required this.label,
    required this.tone,
    this.icon,
    super.key,
  });
  final String label;
  final TagTone tone;
  final AppIcons? icon;

  (Color, Color) get _colors => switch (tone) {
    TagTone.danger => (const Color(0xFFFBD5D5), AppColors.danger),
    TagTone.warning => (const Color(0xFFFBE8BC), AppColors.warning),
    TagTone.neutral => (const Color(0xFFEEF0F5), AppColors.textSecondary),
    TagTone.success => (const Color(0xFFD3F3E1), AppColors.success),
    TagTone.brand => (const Color(0xFFDBE1FC), AppColors.brand),
    TagTone.priority => (const Color(0xFFD3F3E1), AppColors.danger),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors;
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 9 : 7, 3, 9, 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: foreground,
              letterSpacing: 0.12,
            ),
          ),
        ],
      ),
    );
  }
}

class SheetFrame extends StatelessWidget {
  const SheetFrame({
    required this.children,
    this.title,
    this.subtitle,
    this.leading,
    this.closable = false,
    this.gap = 16,
    super.key,
  });
  final List<Widget> children;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final bool closable;
  final double gap;

  bool get _prominent => closable || leading != null;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        28 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            SizedBox(height: _prominent ? 18 : 10),
            if (title != null) ...[
              _header(context),
              SizedBox(height: _prominent ? gap : 10),
            ],
            for (final (index, child) in children.indexed) ...[
              if (index > 0) SizedBox(height: gap),
              child,
            ],
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    crossAxisAlignment: subtitle != null && leading == null
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
    children: [
      if (leading != null) ...[leading!, const SizedBox(width: 12)],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                title!,
                style: _prominent && leading == null
                    ? AppTypography.titleLarge
                    : AppTypography.titleMedium,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: leading == null ? 4 : 2),
              Text(
                subtitle!,
                style: leading == null
                    ? AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      )
                    : AppTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                      ),
              ),
            ],
          ],
        ),
      ),
      if (closable) ...[const SizedBox(width: 10), const SheetCloseButton()],
    ],
  );
}

class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: MaterialLocalizations.of(context).closeButtonTooltip,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(),
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.sunken,
              shape: BoxShape.circle,
            ),
            child: const AppIcon(
              AppIcons.close,
              size: 18,
              color: AppColors.iconPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}

Future<T?> showTaskSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.surface,
      barrierColor: const Color(0x730F1724),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: builder,
    );

class SheetActionGroup extends StatelessWidget {
  const SheetActionGroup({required this.actions, super.key});
  final List<SheetAction> actions;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Column(
      children: [
        for (final (index, action) in actions.indexed) ...[
          if (index > 0)
            const Padding(
              padding: EdgeInsets.only(left: 62),
              child: Divider(height: 1, color: AppColors.borderSubtle),
            ),
          action,
        ],
      ],
    ),
  );
}

class SheetAction extends StatelessWidget {
  const SheetAction({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.onTap,
    this.body,
    this.danger = false,
    this.trailing,
    this.background,
    this.showChevron = true,
    super.key,
  });
  final AppIcons icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String? body;
  final VoidCallback onTap;
  final bool danger;
  final Widget? trailing;
  final Color? background;
  final bool showChevron;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: [title, ?body].join('. '),
    excludeSemantics: true,
    child: Material(
      color: background ?? Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: AppIcon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w500,
                        color: danger
                            ? AppColors.danger
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        body!,
                        style: AppTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing ??
                  (showChevron
                      ? const AppIcon(
                          AppIcons.chevronRight,
                          size: 18,
                          color: AppColors.iconTertiary,
                        )
                      : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
    ),
  );
}

class TaskChoicePill extends StatelessWidget {
  const TaskChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          widthFactor: 1,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? AppColors.brand : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: selected ? null : Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  const AppIcon(
                    AppIcons.checkSmall,
                    size: 14,
                    color: AppColors.inverse,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: selected
                        ? AppColors.inverse
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    required this.categoryKey,
    this.size = 38,
    this.iconSize = 20,
    this.radius = 11,
    this.background,
    super.key,
  });
  final String categoryKey;
  final double size;
  final double iconSize;
  final double radius;
  final Color? background;
  @override
  Widget build(BuildContext context) {
    final visual = taskCategoryVisual(categoryKey);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? visual.background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: AppIcon(visual.icon, size: iconSize, color: visual.color),
    );
  }
}
