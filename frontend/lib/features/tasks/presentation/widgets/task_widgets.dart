import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../households/domain/household_entities.dart';
import '../../../load/presentation/member_colors.dart';
import '../../domain/task_entities.dart';
import '../task_category_visuals.dart';
import '../task_strings.dart';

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
  final VoidCallback? onTap;
  final bool danger;
  final Widget? trailing;
  final Color? background;
  final bool showChevron;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: [title, ?body].join('. '),
    excludeSemantics: true,
    child: Material(
      color: onTap == null
          ? AppColors.sunken
          : background ?? Colors.transparent,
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

class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.placeholder,
    this.error,
    this.icon,
    this.leading,
    this.trailing,
  });
  final String label;
  final String? value;
  final String? placeholder;
  final String? error;
  final AppIcons? icon;
  final Widget? leading;
  final AppIcons? trailing;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: AppTypography.labelMedium),
      const SizedBox(height: 6),
      Semantics(
        button: true,
        label: '$label: ${value ?? placeholder ?? ''}',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.only(
              left: leading == null ? 14 : 10,
              right: 14,
            ),
            decoration: BoxDecoration(
              color: error == null ? AppColors.surface : AppColors.dangerSubtle,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(
                color: error == null
                    ? AppColors.borderStrong
                    : AppColors.borderDanger,
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                if (icon != null) ...[
                  AppIcon(icon!, size: 18, color: AppColors.iconSecondary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    value ?? placeholder ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.fieldInputCompact.copyWith(
                      color: value == null
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (trailing != null)
                  AppIcon(trailing!, size: 18, color: AppColors.iconSecondary),
              ],
            ),
          ),
        ),
      ),
      if (error != null) ...[
        const SizedBox(height: 6),
        Text(
          error!,
          style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
        ),
      ],
    ],
  );
}

class ChoiceRadio extends StatelessWidget {
  const ChoiceRadio({required this.selected, super.key});
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? AppColors.brand : AppColors.surface,
      shape: BoxShape.circle,
      border: selected
          ? null
          : Border.all(color: AppColors.borderStrong, width: 1.5),
    ),
    child: selected
        ? Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.inverse,
              shape: BoxShape.circle,
            ),
          )
        : null,
  );
}

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String body;
  final AppIcons icon;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: '$title. $body',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: EdgeInsets.all(selected ? 13 : 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.brandSubtle : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.borderSelected : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              ChoiceRadio(selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? AppColors.brand
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(body, style: AppTypography.caption),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppIcon(icon, size: 20, color: AppColors.iconSecondary),
            ],
          ),
        ),
      ),
    ),
  );
}

class MemberChoice extends StatelessWidget {
  const MemberChoice({
    super.key,
    required this.member,
    required this.selected,
    required this.onTap,
    this.detail,
    this.load,
  });
  final Member member;
  final bool selected;
  final VoidCallback? onTap;
  final String? detail;
  final ({double share, int? capacity})? load;
  String? get status {
    final capacity = load?.capacity;
    if (capacity == null) return null;
    if (load!.share == capacity) return TaskStrings.atCapacity;
    return load!.share > capacity ? TaskStrings.overloaded : TaskStrings.margin;
  }

  String? get loadLabel =>
      load == null ? null : TaskStrings.weeklyLoad(load!.share, load!.capacity);
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: [member.displayName, ?detail, ?loadLabel, ?status].join('. '),
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 13 : 14,
            vertical: selected ? 11 : 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.borderSelected
                  : AppColors.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AvatarCircle(
                avatar: member.avatar,
                name: member.displayName,
                size: 36,
                borderWidth: 1.5,
                borderColor: memberColor(member.avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.displayName, style: AppTypography.cardTitle),
                    if (load case final weekly?) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(loadLabel!, style: AppTypography.bodySmall),
                          if (status case final label?) ValueTag(label),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value:
                            (weekly.share /
                                    (weekly.capacity == 0
                                        ? 1
                                        : weekly.capacity ?? 100))
                                .clamp(0.0, 1.0),
                        color: status == TaskStrings.overloaded
                            ? AppColors.danger
                            : AppColors.brand,
                        backgroundColor: AppColors.sunken,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                    if (detail != null) ...[
                      const SizedBox(height: 2),
                      Text(detail!, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              if (selected)
                const AppIcon(
                  AppIcons.check,
                  size: 20,
                  color: AppColors.iconBrand,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class WeightSection extends StatelessWidget {
  const WeightSection({
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
    this.gap = 12,
    super.key,
  });
  final AppIcons icon;
  final String title;
  final Widget? trailing;
  final List<Widget> children;
  final double gap;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppIcon(icon, size: 20, color: AppColors.iconSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.cardTitle),
              ),
            ),
            ?trailing,
          ],
        ),
        for (final child in children) ...[SizedBox(height: gap), child],
      ],
    ),
  );
}

class ValueTag extends StatelessWidget {
  const ValueTag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.brandSubtle,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      label,
      style: AppTypography.labelMedium.copyWith(color: AppColors.brand),
    ),
  );
}

class ScaleBoxes extends StatelessWidget {
  const ScaleBoxes({
    required this.label,
    required this.value,
    required this.onChanged,
    this.height = 44,
    super.key,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final double height;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var level = 1; level <= 5; level++) ...[
        if (level > 1) const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            button: true,
            selected: level == value,
            label: '$label $level',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(level),
              child: Container(
                height: height,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: level <= value ? AppColors.brand : AppColors.sunken,
                  borderRadius: BorderRadius.circular(11),
                  border: level <= value
                      ? null
                      : Border.all(color: AppColors.border),
                ),
                child: Text(
                  '$level',
                  style: AppTypography.labelLarge.copyWith(
                    color: level <= value
                        ? AppColors.inverse
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
