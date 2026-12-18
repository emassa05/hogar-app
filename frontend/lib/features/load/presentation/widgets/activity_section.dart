import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/filter_pill.dart';
import '../../../../core/widgets/section_label.dart';
import '../../domain/household_event.dart';
import '../activity_controller.dart';
import '../load_providers.dart';
import '../load_strings.dart';

class ActivitySection extends ConsumerWidget {
  const ActivitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(activityFilterProvider);
    final filterNotifier = ref.read(activityFilterProvider.notifier);
    final members =
        ref.watch(loadHistoryProvider).valueOrNull?.members ?? const [];
    final feed = ref.watch(householdActivityProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 20, bottom: 4),
          child: SectionLabel(label: LoadStrings.activity),
        ),
        _Pills(
          options: [
            (LoadStrings.allMembers, null),
            for (final member in members)
              (
                member.member.displayName.split(' ').first,
                member.member.userId,
              ),
          ],
          selected: filter.userId,
          onSelected: filterNotifier.selectMember,
        ),
        _Pills(
          options: [
            (LoadStrings.allKinds, null),
            for (final kind in ActivityKind.values)
              (LoadStrings.kind(kind), kind),
          ],
          selected: filter.kind,
          onSelected: filterNotifier.selectKind,
        ),
        const SizedBox(height: 8),
        AsyncContent(
          value: feed,
          onRetry: () => ref.invalidate(householdActivityProvider),
          builder: (feed) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (feed.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    filter.userId == null && filter.kind == null
                        ? LoadStrings.noActivity
                        : LoadStrings.noActivityFiltered,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              for (final event in feed.items) _EventTile(event: event),
              if (feed.error != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(error: feed.error!),
              ],
              if (feed.nextCursor != null)
                TextLinkButton(
                  label: LoadStrings.olderActivity,
                  loading: feed.loadingMore,
                  onPressed: () => unawaited(
                    ref.read(householdActivityProvider.notifier).loadMore(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Pills<T> extends StatelessWidget {
  const _Pills({
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final List<(String, T?)> options;
  final T? selected;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (index, (label, value)) in options.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          FilterPill(
            label: label,
            selected: selected == value,
            onSelected: () => onSelected(value),
          ),
        ],
      ],
    ),
  );
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});
  final HouseholdEvent event;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.taskTitle,
          style: AppTypography.bodyMediumStrong.copyWith(
            color: event.taskDeleted ? AppColors.textTertiary : null,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          [
            LoadStrings.eventType(event.type),
            event.actor?.displayName ?? LoadStrings.automatic,
            LoadStrings.moment(event.occurredAt),
          ].join(' · '),
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}
