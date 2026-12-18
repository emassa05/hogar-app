import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/network/request_options.dart';
import 'package:hogar_app/features/comments/data/comment_repository.dart';
import 'package:hogar_app/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:hogar_app/features/load/data/load_repository_impl.dart';
import 'package:hogar_app/features/load/domain/load_distribution.dart';
import 'package:hogar_app/features/notifications/data/notification_repository_impl.dart';
import 'package:hogar_app/features/notifications/domain/notification_entities.dart';
import 'package:hogar_app/features/routines/data/routine_repository.dart';
import 'package:hogar_app/features/routines/domain/routine_entities.dart';
import 'package:hogar_app/features/suggestions/data/suggestion_repository_impl.dart';
import 'package:hogar_app/features/suggestions/domain/suggestion_entities.dart';
import 'package:hogar_app/features/swaps/data/swap_repository.dart';
import 'package:hogar_app/features/swaps/domain/swap_request.dart';
import 'package:hogar_app/features/tasks/data/task_repository_impl.dart';
import 'package:hogar_app/features/tasks/domain/task_entities.dart';
import 'package:hogar_app/features/tasks/domain/task_repository.dart';

import 'n6_scenarios.dart';
import 'support/e2e_client.dart';

TaskDetails workDetails(String title, DateTime dueDate, int minutes) =>
    TaskDetails(
      title: title,
      categoryKey: 'cleaning',
      dueDate: dueDate,
      estimatedDurationMinutes: minutes,
      effort: 3,
      mentalLoad: 1,
    );

Future<HouseholdTask> createWorkTask(
  E2eClient client,
  String householdId,
  String assigneeId,
  String title,
  DateTime dueDate,
  int minutes,
) => requireSuccess(
  client.container
      .read(taskRepositoryProvider)
      .create(
        householdId,
        TaskDraft(
          details: workDetails(title, dueDate, minutes),
          kind: TaskKind.individual,
          assigneeUserIds: [assigneeId],
        ),
        IdempotentAction().key,
      ),
);

Future<void> exerciseHouseholdWork(E2eClient admin, E2eClient member) async {
  final owner = await admin.register(name: 'Work Admin');
  final guest = await member.register(name: 'Work Member');
  final household = await createN6Household(admin);
  final id = household.id;
  await joinN6Household(admin, member, id);

  final dashboards = admin.container.read(dashboardRepositoryProvider);
  final empty = await requireSuccess(dashboards.load(id));
  expect(empty.isClear, isTrue);
  expect(empty.planned.taskCount, 0);
  final today = empty.weekEnd;

  final own = await createWorkTask(
    admin,
    id,
    owner.user.id,
    'Fregar',
    today,
    60,
  );
  final others = await createWorkTask(
    admin,
    id,
    guest.user.id,
    'Barrer',
    today,
    30,
  );
  final tasks = admin.container.read(taskRepositoryProvider);
  final listed = await requireSuccess(tasks.list(id, const TaskQuery()));
  expect(
    listed.items.map((task) => task.id),
    unorderedEquals([own.id, others.id]),
  );

  final load = admin.container.read(loadRepositoryProvider);
  final distribution = await requireSuccess(
    load.distribution(id, period: LoadPeriod.week, date: today),
  );
  expect(distribution.capacityStatus, CapacityStatus.notConfigured);
  expect(distribution.totalPlanned.durationMinutes, 90);
  expect(distribution.totalPlanned.loadIndex, 180);
  expect(distribution.members.length, 2);

  final swaps = admin.container.read(swapRepositoryProvider);
  final swap = await requireSuccess(
    swaps.propose(
      id,
      offeredParticipationId: own.participations.single.id,
      requestedParticipationId: others.participations.single.id,
      message: null,
      actionKey: IdempotentAction().key,
    ),
  );
  final memberSwaps = member.container.read(swapRepositoryProvider);
  expect((await requireSuccess(memberSwaps.incoming(id))).single.id, swap.id);
  final accepted = await requireSuccess(
    memberSwaps.accept(id, swap.id, IdempotentAction().key),
  );
  expect(accepted.status, SwapStatus.accepted);

  final comments = member.container.read(commentRepositoryProvider);
  await requireSuccess(
    comments.create(id, own.id, 'Yo me encargo', IdempotentAction().key),
  );
  expect(
    (await requireSuccess(comments.list(id, own.id))).single.text,
    'Yo me encargo',
  );

  final memberTasks = member.container.read(taskRepositoryProvider);
  final completed = await requireSuccess(
    memberTasks.complete(
      id,
      own.id,
      own.participations.single.id,
      45,
      IdempotentAction().key,
    ),
  );
  expect(completed.status, TaskStatus.completed);
  final completedOn = completed.completedAt!.toLocal();
  await requireSuccess(
    memberTasks.createUnplanned(
      id,
      UnplannedTaskDraft(
        title: 'Cambiar ampolleta',
        categoryKey: 'cleaning',
        performedOn: completedOn,
        actualDurationMinutes: 10,
        effort: 1,
        mentalLoad: 1,
      ),
      IdempotentAction().key,
    ),
  );
  final routine = await requireSuccess(
    admin.container
        .read(routineRepositoryProvider)
        .create(
          id,
          RoutineDraft(
            details: workDetails('Lavar ropa', today, 20),
            frequency: RoutineFrequency.weekly,
            weekdays: {today.weekday - 1},
            distribution: RoutineDistribution.fixed,
            memberIds: [owner.user.id],
          ),
          IdempotentAction().key,
        ),
  );
  expect(routine.title, 'Lavar ropa');

  final statistics = await requireSuccess(
    load.statistics(id, from: empty.weekStart, to: empty.weekEnd),
  );
  final guestStatistics = statistics.members.singleWhere(
    (value) => value.member.userId == guest.user.id,
  );
  expect(guestStatistics.completedCount, 2);
  expect(guestStatistics.unplannedCount, 1);
  expect(guestStatistics.reassignedCount, 1);
  expect(statistics.series, isNotEmpty);
  expect(
    (await requireSuccess(dashboards.load(id))).planned.taskCount,
    greaterThan(0),
  );

  final suggestions = await requireSuccess(
    admin.container.read(suggestionRepositoryProvider).list(id),
  );
  expect(suggestions.generationStatus, GenerationStatus.capacityNotConfigured);
  expect(suggestions.items, isEmpty);

  final inbox = admin.container.read(notificationRepositoryProvider);
  final page = await requireSuccess(inbox.list(householdId: id));
  expect(
    page.items.map((value) => value.type),
    containsAll([NotificationType.memberJoined, NotificationType.swapResolved]),
  );
  expect(page.unreadCount, greaterThanOrEqualTo(2));
  await requireSuccess(inbox.markRead(page.items.first.id));
  await requireSuccess(inbox.markAllRead(id));
  expect((await requireSuccess(inbox.list(householdId: id))).unreadCount, 0);
}
