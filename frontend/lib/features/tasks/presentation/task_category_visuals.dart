import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_icon.dart';

typedef TaskCategoryVisual = ({
  AppIcons icon,
  Color color,
  Color solid,
  Color background,
  String? description,
});

const _pinkText = Color(0xFF9E1F54);
const _pinkSolid = Color(0xFFC2306F);
const _pinkSubtle = Color(0xFFFDF0F6);
const _purpleText = Color(0xFF6626C9);
const _purpleSubtle = Color(0xFFF4F0FE);

TaskCategoryVisual taskCategoryVisual(String key) => switch (key) {
  'cleaning' => (
    icon: AppIcons.broom,
    color: AppColors.categoryTwoText,
    solid: AppColors.categoryTwo,
    background: AppColors.categoryTwoSubtle,
    description: 'Baños, suelos y superficies',
  ),
  'laundry' => (
    icon: AppIcons.sparkles,
    color: AppColors.categoryTwoText,
    solid: AppColors.categoryTwo,
    background: AppColors.categoryTwoSubtle,
    description: 'Lavar, tender y planchar',
  ),
  'food' => (
    icon: AppIcons.food,
    color: AppColors.categoryThreeText,
    solid: AppColors.categoryThree,
    background: AppColors.categoryThreeSubtle,
    description: 'Cocinar, fregar, planificar menús',
  ),
  'shopping' => (
    icon: AppIcons.cart,
    color: AppColors.categoryOneText,
    solid: AppColors.categoryOne,
    background: AppColors.categoryOneSubtle,
    description: 'Supermercado, farmacia, encargos',
  ),
  'errands' => (
    icon: AppIcons.doc,
    color: _purpleText,
    solid: AppColors.categoryFive,
    background: _purpleSubtle,
    description: 'Facturas, trámites, citas',
  ),
  'maintenance' => (
    icon: AppIcons.tool,
    color: AppColors.categorySixText,
    solid: AppColors.categorySix,
    background: AppColors.categorySixSubtle,
    description: 'Reparaciones y arreglos',
  ),
  'garden' => (
    icon: AppIcons.sparkle,
    color: AppColors.categoryTwoText,
    solid: AppColors.categoryTwo,
    background: AppColors.categoryTwoSubtle,
    description: 'Riego, poda y cuidado de plantas',
  ),
  'pets' => (
    icon: AppIcons.pawOutline,
    color: _pinkText,
    solid: _pinkSolid,
    background: _pinkSubtle,
    description: 'Paseos, comida, veterinario',
  ),
  'children' || 'care' => (
    icon: AppIcons.heart,
    color: AppColors.categoryFourText,
    solid: AppColors.categoryFour,
    background: AppColors.categoryFourSubtle,
    description: key == 'children'
        ? 'Rutinas, colegio y actividades'
        : 'Personas mayores y dependientes',
  ),
  'waste' => (
    icon: AppIcons.trash,
    color: AppColors.iconSecondary,
    solid: AppColors.borderStrong,
    background: AppColors.sunken,
    description: 'Basura, reciclaje y contenedores',
  ),
  _ => (
    icon: AppIcons.template,
    color: AppColors.iconSecondary,
    solid: AppColors.borderStrong,
    background: AppColors.sunken,
    description: null,
  ),
};
