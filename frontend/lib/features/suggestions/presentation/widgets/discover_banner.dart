import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';

class DiscoverBanner extends StatelessWidget {
  const DiscoverBanner({
    required this.title,
    required this.body,
    this.onTap,
    super.key,
  });
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: '$title. $body',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.discoverSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderDiscover),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.iconDiscover,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const AppIcon(
                AppIcons.sparkle,
                size: 18,
                color: AppColors.inverse,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.categorySixText,
                    ),
                  ),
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
            if (onTap != null) ...[
              const SizedBox(width: 12),
              const AppIcon(
                AppIcons.chevronRight,
                size: 20,
                color: AppColors.iconDiscover,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
