import 'package:flutter/material.dart';

import '../motion/pressable_scale.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_shadows.dart';
import 'app_icon.dart';

class FloatingAddButton extends StatelessWidget {
  const FloatingAddButton({
    required this.label,
    required this.onPressed,
    super.key,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: PressableScale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppGradients.brand,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppShadows.floatingAction,
          ),
          child: const AppIcon(
            AppIcons.plus,
            size: 24,
            color: AppColors.inverse,
          ),
        ),
      ),
    ),
  );
}
