import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/request_options.dart';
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
import '../../../swaps/presentation/swap_controllers.dart';
import '../../../swaps/presentation/swap_strings.dart';
import '../../domain/notification_entities.dart';
import '../notification_controller.dart';
import '../notification_feed.dart';
import '../notification_strings.dart';
import '../widgets/notification_card.dart';

extension on AppNotification {
  String? identifier(String key) {
    final value = data[key];
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  String? get swapId => identifier('swap_request_id');

  (String, Map<String, String>)? get destination {
    switch (type) {
      case NotificationType.swapRequest:
      case NotificationType.swapResolved:
        final id = swapId;
        return id == null
            ? (RouteNames.tasks, {})
            : (RouteNames.swapDetail, {'swapId': id});
      case NotificationType.taskDue:
      case NotificationType.taskReminder:
      case NotificationType.routineWithoutCandidate:
        final id = identifier('task_id');
        return id == null
            ? (RouteNames.tasks, {})
            : (RouteNames.taskDetail, {'taskId': id});
      case NotificationType.suggestionPending:
      case NotificationType.suggestionResolved:
        final id = identifier('suggestion_id');
        return id == null
            ? (RouteNames.suggestions, {})
            : (RouteNames.suggestionDetail, {'suggestionId': id});
      case NotificationType.memberJoined:
        final id = identifier('user_id');
        return id == null
            ? (RouteNames.householdSettings, {})
            : (
                RouteNames.memberProfile,
                {'householdId': householdId, 'userId': id},
              );
      case NotificationType.unknown:
        return null;
    }
  }
}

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

  final _acceptKeys = <String, IdempotentAction>{};
  final _answered = <String>{};
  String? _responding;
  bool _accepting = false;
  String? _failed;

  void _open(AppNotification item) {
    unawaited(_controller.markRead(item));
    if (item.destination case (final route, final parameters)) {
      unawaited(context.pushNamed(route, pathParameters: parameters));
    }
  }

  Future<void> _respond(
    AppNotification item,
    String id, {
    required bool accept,
  }) async {
    if (_responding != null) return;
    setState(() {
      _responding = item.id;
      _accepting = accept;
      _failed = null;
    });
    final actions = ref.read(swapActionsProvider(item.householdId).notifier);
    final result = accept
        ? await actions.accept(
            id,
            _acceptKeys.putIfAbsent(id, IdempotentAction.new).key,
          )
        : await actions.decline(id);
    if (!mounted) return;
    setState(() {
      _responding = null;
      if (result == null) {
        _failed = item.id;
      } else {
        _answered.add(id);
      }
    });
    if (result != null) {
      final items = ref.read(notificationControllerProvider).valueOrNull?.items;
      final current = items?.where((entry) => entry.id == item.id).firstOrNull;
      if (current != null) await _controller.markRead(current);
    }
  }

  Widget? _actions(AppNotification item) {
    final id = item.swapId;
    if (!item.isUnread ||
        item.type != NotificationType.swapRequest ||
        id == null ||
        _answered.contains(id)) {
      return null;
    }
    final state = ref.watch(swapActionsProvider(item.householdId));
    final loading = _responding == item.id;
    final enabled = !state.busy && _responding == null;
    final buttons = [
      PrimaryButton(
        compact: true,
        label: NotificationStrings.accept,
        loading: loading && _accepting,
        onPressed: enabled ? () => _respond(item, id, accept: true) : null,
      ),
      SecondaryButton(
        label: SwapStrings.decline,
        loading: loading && !_accepting,
        onPressed: enabled ? () => _respond(item, id, accept: false) : null,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        children: [
          if (_failed == item.id && state.error != null)
            ErrorBanner(error: state.error!),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(14) > 17) {
                return Column(spacing: 8, children: buttons);
              }
              return Row(
                spacing: 8,
                children: [
                  for (final button in buttons) Expanded(child: button),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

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
              onTap: _responding == item.id ? null : () => _open(item),
              actions: _actions(item),
            ),
          ),
      ],
    ];
  }

  Widget _content(NotificationFeed feed) {
    if (_responding != null && feed.items.isNotEmpty) {
      ref.watch(swapActionsProvider(feed.items.first.householdId));
    }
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
