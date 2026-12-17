import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../tasks/domain/task_entities.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';

class SwapSideCard extends StatelessWidget {
  const SwapSideCard({
    required this.label,
    required this.title,
    required this.detail,
    this.person,
    this.placeholder = false,
    this.dashed = false,
    this.trailing,
    this.onTap,
    super.key,
  });
  final String label;
  final String title;
  final String detail;
  final TaskPerson? person;
  final bool placeholder;
  final bool dashed;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (person != null)
            PersonAvatar(person: person!, size: 32)
          else
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.brandSubtle,
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: placeholder ? AppColors.textDisabled : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(detail, style: AppTypography.dataSmall),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
    final radius = BorderRadius.circular(14);
    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: dashed
            ? CustomPaint(
                painter: const DashedBorderPainter(
                  color: AppColors.borderStrong,
                  radius: 14,
                ),
                child: content,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: AppColors.border),
                ),
                child: content,
              ),
      ),
    );
  }
}

class SwapDivider extends StatelessWidget {
  const SwapDivider({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: AppColors.borderSubtle, height: 1)),
      const SizedBox(width: 10),
      Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.brandSubtle,
          shape: BoxShape.circle,
        ),
        child: const AppIcon(AppIcons.swap, color: AppColors.iconBrand),
      ),
      const SizedBox(width: 10),
      const Expanded(child: Divider(color: AppColors.borderSubtle, height: 1)),
    ],
  );
}

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.color, required this.radius});
  final Color color;
  final double radius;
  static const dash = 5.0;
  static const gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
