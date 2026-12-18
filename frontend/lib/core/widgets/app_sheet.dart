import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'app_icon.dart';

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

Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) =>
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

class SheetButtons extends StatelessWidget {
  const SheetButtons({
    required this.primary,
    required this.busy,
    this.cancelLabel = AppStrings.cancel,
    super.key,
  });
  final Widget primary;
  final bool busy;
  final String cancelLabel;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        const SizedBox(height: 8),
        SecondaryButton(
          label: cancelLabel,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

class DangerButton extends StatelessWidget {
  const DangerButton({
    required this.label,
    required this.loading,
    required this.onPressed,
    super.key,
  });
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: AppColors.iconDanger,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 48,
          child: Center(
            child: loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.inverse,
                    ),
                  )
                : Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.inverse,
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirmWithSheet(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? body,
  Widget? summary,
  String cancelLabel = AppStrings.cancel,
  bool danger = false,
}) async =>
    await showAppSheet<bool>(
      context,
      (_) => ConfirmationSheet(
        title: title,
        body: body,
        summary: summary,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        danger: danger,
      ),
    ) ??
    false;

class ConfirmationSheet extends StatelessWidget {
  const ConfirmationSheet({
    required this.title,
    required this.confirmLabel,
    this.body,
    this.summary,
    this.cancelLabel = AppStrings.cancel,
    this.danger = false,
    super.key,
  });
  final String title;
  final String confirmLabel;
  final String? body;
  final Widget? summary;
  final String cancelLabel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    void confirm() => Navigator.of(context).pop(true);
    return SheetFrame(
      title: title,
      gap: 10,
      children: [
        if (body != null)
          Text(
            body!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ?summary,
        SheetButtons(
          primary: danger
              ? DangerButton(
                  label: confirmLabel,
                  loading: false,
                  onPressed: confirm,
                )
              : PrimaryButton(
                  label: confirmLabel,
                  compact: true,
                  onPressed: confirm,
                ),
          busy: false,
          cancelLabel: cancelLabel,
        ),
      ],
    );
  }
}
