import 'dart:ui';

import '../../../core/session/session_user.dart';
import '../../../core/theme/app_colors.dart';

Color memberColor(AvatarChoice? avatar) => switch (avatar) {
  AvatarChoice.indigo => AppColors.categoryOne,
  AvatarChoice.green => AppColors.categoryTwo,
  AvatarChoice.yellow => AppColors.categoryThree,
  AvatarChoice.peach || null => AppColors.categoryFour,
  AvatarChoice.pink => AppColors.categoryFive,
  AvatarChoice.sky => AppColors.categorySix,
};
