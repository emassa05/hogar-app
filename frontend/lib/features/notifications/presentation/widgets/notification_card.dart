import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/notification_entities.dart';
import '../notification_strings.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.onTap,
    this.actions,
    super.key,
  });
  final AppNotification notification;
  final VoidCallback? onTap;
  final Widget? actions;

  (AppIcons, Color, Color) get _visual => switch (notification.type) {
    NotificationType.swapRequest || NotificationType.swapResolved => (
      AppIcons.swap,
      AppColors.discoverSubtle,
      AppColors.iconDiscover,
    ),
    NotificationType.taskDue => (
      AppIcons.alert,
      AppColors.dangerSubtle,
      AppColors.iconDanger,
    ),
    NotificationType.suggestionPending || NotificationType.suggestionResolved =>
      (AppIcons.sparkle, AppColors.discoverSubtle, AppColors.iconDiscover),
    NotificationType.routineWithoutCandidate => (
      AppIcons.hand,
      AppColors.successSubtle,
      AppColors.iconSuccess,
    ),
    NotificationType.taskReminder => (
      AppIcons.calendar,
      AppColors.warningSubtle,
      AppColors.iconWarning,
    ),
    NotificationType.memberJoined || NotificationType.unknown => (
      AppIcons.users,
      AppColors.brandSubtle,
      AppColors.iconBrand,
    ),
  };

  static String _time(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final (icon, background, color) = _visual;
    final unread = notification.isUnread;
    final highlighted =
        unread && notification.type == NotificationType.swapRequest;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: highlighted ? AppColors.categorySix : AppColors.borderSubtle,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            onTap: onTap,
            button: true,
            label: [
              if (unread) NotificationStrings.unread,
              notification.title,
              notification.body,
              _time(notification.createdAt),
            ].join('. '),
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconTile(
                      icon: icon,
                      background: background,
                      color: color,
                      size: 34,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,
                                  style: AppTypography.titleSmall.copyWith(
                                    color: unread
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _time(notification.createdAt),
                                style: AppTypography.dataSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            notification.body,
                            style: AppTypography.bodySmall.copyWith(
                              color: unread
                                  ? AppColors.textSecondary
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (actions != null) actions!,
        ],
      ),
    );
  }
}
