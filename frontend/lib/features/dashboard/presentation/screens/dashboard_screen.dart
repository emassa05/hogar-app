import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../../core/widgets/tab_layout.dart';
import '../../../households/domain/household_entities.dart';
import '../../../load/domain/load_distribution.dart';
import '../../../load/presentation/load_providers.dart';
import '../../../load/presentation/load_strings.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../tasks/domain/task_entities.dart' show HouseholdTask;
import '../../../tasks/presentation/task_controllers.dart';
import '../../../tasks/presentation/widgets/task_sheets.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../../domain/dashboard_entities.dart';
import '../dashboard_providers.dart';
import '../dashboard_strings.dart';
import '../widgets/dashboard_states.dart';
import '../widgets/dashboard_task_card.dart';
import '../widgets/my_load_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      sessionControllerProvider.select((value) => value.user?.name ?? ''),
    );
    final dashboard = ref.watch(dashboardProvider);
    final load = ref.watch(currentWeekLoadProvider).valueOrNull;
    return TabLayout(
      tab: AppTab.home,
      title: DashboardStrings.greeting(name),
      actions: const [NotificationBell()],
      alerts: {if (load?.isImbalanced ?? false) AppTab.load},
      child: dashboard.when(
        skipLoadingOnRefresh: false,
        loading: () => const DashboardSkeleton(),
        error: (error, _) => ErrorBanner(
          error: error is AppException ? error : const UnexpectedException(),
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (value) => value == null
            ? const DashboardSkeleton()
            : _DashboardContent(dashboard: value, load: load),
      ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({required this.dashboard, required this.load});
  final Dashboard dashboard;
  final LoadDistribution? load;

  int? get _balancedThreshold {
    final week = load;
    if (week == null ||
        week.capacityStatus != CapacityStatus.configured ||
        week.isImbalanced) {
      return null;
    }
    return week.imbalanceThresholdPercent;
  }

  Future<void> _take(
    BuildContext context,
    WidgetRef ref,
    DashboardTask task,
    DateTime today,
  ) async {
    final householdId = dashboard.household.id;
    final detail = taskDetailProvider(householdId, task.id);
    ref.read(taskActionsProvider(householdId).notifier).clearError();
    final taken = await showTaskSheet<HouseholdTask>(
      context,
      (_) => Consumer(
        builder: (context, ref, _) => AsyncContent(
          value: ref.watch(detail),
          onRetry: () => ref.invalidate(detail),
          builder: (value) => value.firstFreeParticipation == null
              ? const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(DashboardStrings.unavailable),
                  ),
                )
              : TakeTaskSheet(task: value, today: today),
        ),
      ),
    );
    if (context.mounted && taken != null) {
      ref
        ..invalidate(dashboardProvider)
        ..invalidate(currentWeekLoadProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (dashboard.isClear) {
      final household = dashboard.household;
      final threshold = _balancedThreshold;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardClearState(
            onUseTemplate: household.myRole == MemberRole.admin
                ? () => context.pushNamed(
                    RouteNames.householdTemplates,
                    pathParameters: {'householdId': household.id},
                  )
                : null,
          ),
          if (threshold != null) ...[
            const SizedBox(height: 16),
            InfoBanner(
              tone: BannerTone.success,
              icon: AppIcons.balance,
              title: LoadStrings.balancedTitle,
              message: LoadStrings.balancedBody(threshold),
            ),
          ],
        ],
      );
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = dashboard.currentTask;
    final rest = dashboard.restOfToday;
    final todayMinutes = dashboard.today.fold<int>(
      0,
      (sum, task) => sum + task.estimatedDurationMinutes,
    );
    Widget card(DashboardTask task, TaskCardTone tone) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DashboardTaskCard(
        task: task,
        tone: tone,
        today: today,
        onTap: () => context.pushNamed(
          RouteNames.taskDetail,
          pathParameters: {'taskId': task.id},
        ),
        onTake: tone == TaskCardTone.available
            ? () => _take(context, ref, task, today)
            : null,
      ),
    );
    Widget header(String label, {int? count, String? trailing}) => Padding(
      padding: const EdgeInsets.only(top: 22, left: 4),
      child: SectionLabel(label: label, count: count, trailing: trailing),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MyLoadCard(
          dashboard: dashboard,
          onTap: () => context.goNamed(RouteNames.load),
        ),
        if (dashboard.overdue.isNotEmpty) ...[
          header(DashboardStrings.overdue, count: dashboard.overdue.length),
          for (final task in dashboard.overdue)
            card(task, TaskCardTone.overdue),
        ],
        if (current != null) ...[
          header(DashboardStrings.current, trailing: DashboardStrings.now),
          card(current, TaskCardTone.current),
        ],
        if (rest.isNotEmpty) ...[
          header(
            DashboardStrings.today,
            count: dashboard.today.length,
            trailing: DashboardStrings.duration(todayMinutes),
          ),
          for (final task in rest) card(task, TaskCardTone.today),
        ],
        if (dashboard.available.isNotEmpty) ...[
          header(DashboardStrings.available, count: dashboard.available.length),
          for (final task in dashboard.available)
            card(task, TaskCardTone.available),
        ],
      ],
    );
  }
}
