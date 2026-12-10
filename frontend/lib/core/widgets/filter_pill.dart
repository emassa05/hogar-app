import 'dart:async';

import 'package:flutter/material.dart';

import '../motion/app_haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: selected
          ? null
          : () {
              unawaited(AppHaptics.selection());
              onSelected();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? AppColors.brand : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: selected ? null : Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? AppColors.inverse : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
