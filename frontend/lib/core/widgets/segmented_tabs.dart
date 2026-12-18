import 'dart:async';

import 'package:flutter/material.dart';

import '../motion/app_haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  static const _shadow = [
    BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x0F2A2419)),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.sunken,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (final value in values)
          Expanded(child: _segment(value, value == selected)),
      ],
    ),
  );

  Widget _segment(T value, bool active) => Semantics(
    button: true,
    selected: active,
    label: labelOf(value),
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: active
          ? null
          : () {
              unawaited(AppHaptics.selection());
              onSelected(value);
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : null,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active ? _shadow : null,
        ),
        child: Text(
          labelOf(value),
          textAlign: TextAlign.center,
          style: AppTypography.labelSmall.copyWith(
            color: active ? AppColors.textPrimary : AppColors.textTertiary,
          ),
        ),
      ),
    ),
  );
}
