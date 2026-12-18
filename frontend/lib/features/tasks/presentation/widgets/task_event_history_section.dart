import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../domain/task_entities.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import 'task_widgets.dart';

class TaskEventHistorySection extends ConsumerWidget {
  const TaskEventHistorySection({
    required this.householdId,
    required this.taskId,
    super.key,
  });
  final String householdId;
  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = taskEventHistoryProvider(householdId, taskId);
    final history = ref.watch(provider);
    final feed = history.valueOrNull;
    final today = TaskDates.dateOnly(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: TaskStrings.history),
        const SizedBox(height: 16),
        if (history.hasError && feed == null)
          ErrorBanner(
            error: history.error is AppException
                ? history.error! as AppException
                : const UnexpectedException(),
            onRetry: () => ref.invalidate(provider),
          )
        else if (feed != null && feed.items.isEmpty)
          Text(
            TaskStrings.historyEmpty,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          )
        else if (feed != null) ...[
          for (final (index, event) in feed.items.indexed) ...[
            if (index > 0) const SizedBox(height: 10),
            TaskEventTile(event: event, today: today),
          ],
          if (feed.error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(
              error: feed.error!,
              onRetry: () => unawaited(ref.read(provider.notifier).loadMore()),
            ),
          ] else if (feed.nextCursor != null)
            TextLinkButton(
              label: TaskStrings.historyLoadMore,
              loading: feed.loadingMore,
              onPressed: () =>
                  unawaited(ref.read(provider.notifier).loadMore()),
            ),
        ],
      ],
    );
  }
}

class TaskEventTile extends StatelessWidget {
  const TaskEventTile({required this.event, required this.today, super.key});
  final TaskEvent event;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final actor = event.actor;
    final minutes = event.actualDurationMinutes;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          if (actor != null) ...[
            PersonAvatar(person: actor, size: 28),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TaskStrings.eventLabel(event.type),
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    actor?.displayName ?? TaskStrings.historyUnknownActor,
                    TaskStrings.moment(event.occurredAt.toLocal(), today),
                    if (minutes != null) TaskStrings.registeredMinutes(minutes),
                  ].join(' · '),
                  style: AppTypography.dataSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
