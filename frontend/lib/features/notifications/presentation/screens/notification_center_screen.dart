import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/filter_pill.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/step_header.dart';
import '../../domain/notification_entities.dart';
import '../notification_controller.dart';
import '../notification_feed.dart';
import '../notification_strings.dart';
import '../widgets/notification_card.dart';

enum _Option { markAllRead, settings }

class NotificationCenterScreen extends ConsumerStatefulWidget {
  const NotificationCenterScreen({super.key});
  @override
  ConsumerState<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState
    extends ConsumerState<NotificationCenterScreen> {
  NotificationFilter _filter = NotificationFilter.all;

  NotificationController get _controller =>
      ref.read(notificationControllerProvider.notifier);

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.home);
    }
  }

  static String _groupLabel(DateTime date, DateTime today) {
    final local = date.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final difference = today.difference(day).inDays;
    if (difference == 0) return NotificationStrings.today;
    if (difference == 1) return NotificationStrings.yesterday;
    return NotificationStrings.day(local);
  }

  List<Widget> _groups(List<AppNotification> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final groups = <String, List<AppNotification>>{};
    for (final item in items) {
      groups
          .putIfAbsent(_groupLabel(item.createdAt, today), () => [])
          .add(item);
    }
    return [
      for (final MapEntry(key: label, value: entries) in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: SectionLabel(label: label, count: entries.length),
        ),
        for (final item in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NotificationCard(
              notification: item,
              onTap: () => unawaited(_controller.markRead(item)),
            ),
          ),
      ],
    ];
  }

  Widget _content(NotificationFeed feed) {
    final items = feed.filtered(_filter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (feed.error != null) ...[
          ErrorBanner(error: feed.error!),
          const SizedBox(height: 12),
        ],
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              _filter == NotificationFilter.all
                  ? NotificationStrings.empty
                  : NotificationStrings.emptyFiltered,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          )
        else
          ..._groups(items),
        if (feed.nextCursor != null)
          TextLinkButton(
            label: NotificationStrings.loadMore,
            loading: feed.loadingMore,
            onPressed: () => unawaited(_controller.loadMore()),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(notificationControllerProvider);
    final hasUnread = (feed.valueOrNull?.unreadCount ?? 0) > 0;
    return AppScaffold(
      variant: ScaffoldVariant.household,
      bodyPadding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepHeader(
            title: NotificationStrings.title,
            onBack: _back,
            trailing: PopupMenuButton<_Option>(
              icon: const AppIcon(AppIcons.more),
              tooltip: NotificationStrings.more,
              position: PopupMenuPosition.under,
              itemBuilder: (_) => [
                if (hasUnread)
                  const PopupMenuItem(
                    value: _Option.markAllRead,
                    child: Text(NotificationStrings.markAllRead),
                  ),
                const PopupMenuItem(
                  value: _Option.settings,
                  child: Text(NotificationStrings.settings),
                ),
              ],
              onSelected: (option) {
                switch (option) {
                  case _Option.markAllRead:
                    unawaited(_controller.markAllRead());
                  case _Option.settings:
                    unawaited(
                      context.pushNamed(RouteNames.notificationSettings),
                    );
                }
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final (index, filter)
                    in NotificationFilter.values.indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  FilterPill(
                    label: switch (filter) {
                      NotificationFilter.all => NotificationStrings.all,
                      NotificationFilter.tasks => NotificationStrings.tasks,
                      NotificationFilter.distribution =>
                        NotificationStrings.distribution,
                    },
                    selected: _filter == filter,
                    onSelected: () => setState(() => _filter = filter),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomBar: const AppTabBar(current: AppTab.home),
      child: AsyncContent(
        value: feed,
        onRetry: () => ref.invalidate(notificationControllerProvider),
        builder: _content,
      ),
    );
  }
}
