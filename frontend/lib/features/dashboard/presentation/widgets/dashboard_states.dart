import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/section_label.dart';
import '../dashboard_strings.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  static Widget _bar(double height, {double? width, Color? color}) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: color ?? AppColors.neutral,
      borderRadius: BorderRadius.circular(6),
    ),
  );

  static Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppStrings.loading,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card([
            _bar(14, width: 150),
            const SizedBox(height: 12),
            _bar(14),
            const SizedBox(height: 14),
            for (var row = 0; row < 3; row++) ...[
              _bar(10, color: AppColors.sunken),
              const SizedBox(height: 12),
            ],
          ]),
          const SizedBox(height: 24),
          const SectionLabel(label: DashboardStrings.today),
          const SizedBox(height: 16),
          for (var card = 0; card < 3; card++) ...[
            _card([
              _bar(14),
              const SizedBox(height: 10),
              _bar(10, width: 125, color: AppColors.sunken),
              const SizedBox(height: 10),
              _bar(10, width: 92, color: AppColors.sunken),
            ]),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          Text(
            DashboardStrings.loading,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    ),
  );
}

class DashboardClearState extends StatelessWidget {
  const DashboardClearState({required this.onUseTemplate, super.key});
  final VoidCallback? onUseTemplate;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _DashedBorder(),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        children: [
          const _ClearIllustration(),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              DashboardStrings.clearTitle,
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            DashboardStrings.clearBody,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
          if (onUseTemplate != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onUseTemplate,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              icon: const AppIcon(
                AppIcons.template,
                size: 16,
                color: AppColors.inverse,
              ),
              label: const Text(DashboardStrings.useTemplate),
            ),
          ],
        ],
      ),
    ),
  );
}

class _ClearIllustration extends StatelessWidget {
  const _ClearIllustration();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 100,
      height: 92,
      child: Stack(
        children: [
          Positioned(
            left: 4,
            top: 0,
            child: Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                color: AppColors.sunken,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -4,
            top: 28,
            child: _pill(68, AppColors.successSurface),
          ),
          Positioned(left: 22, top: 48, child: _pill(52, AppColors.focus)),
          Positioned(
            left: 70,
            top: 56,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: AppColors.successSurface,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  static Widget _pill(double width, Color color) => Container(
    width: width,
    height: 12,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppRadius.extraLarge),
        ),
      );
    final paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(AppRadius.extraLarge),
      ),
      Paint()..color = AppColors.surface.withValues(alpha: 0.6),
    );
    for (final metric in path.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 9) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder oldDelegate) => false;
}
