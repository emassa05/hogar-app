import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/routines/domain/routine_entities.dart';
import 'package:hogar_app/features/routines/presentation/routine_strings.dart';
import 'package:hogar_app/features/tasks/domain/task_repository.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _routinesPath = '/households/household-1/routines';

Map<String, dynamic> _routineJson() => {
  'id': 'routine-1',
  'title': 'Sacar la basura',
  'recurrence_label': 'Todos los días',
  'version': 1,
  'next_occurrence_on': todayIso(),
};

Map<String, dynamic> _household({String role = 'admin'}) => {
  ...householdJson(role: role),
  'members': [
    memberJson(role: role),
    memberJson(id: 'user-2', role: 'member', isMe: false),
  ],
};

HttpResponder _responder({
  String role = 'admin',
  Map<String, dynamic>? detail,
  ResponseBody Function(RequestOptions)? onWrite,
}) => (request) async {
  if (request.method != 'GET') {
    if (onWrite != null) return onWrite(request);
    return jsonResponse(_routineJson(), 201);
  }
  if (request.path == '/catalog/task-categories') {
    return jsonResponse(categoriesJson());
  }
  if (request.path == '/households/household-1') {
    return jsonResponse(_household(role: role));
  }
  if (request.path.startsWith('/households/household-1/tasks/')) {
    return jsonResponse(detail ?? taskJson());
  }
  return jsonResponse(taskPageJson(const []));
};

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
    .toList();

Future<void> _openRoutineStep(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText).first, 'Sacar la basura');
  await settle(tester);
  await tapText(tester, TaskStrings.chooseCategory);
  await tapText(tester, 'Ropa');
  await tester.tap(find.bySemanticsLabel(RegExp(RoutineStrings.makeRoutine)));
  await settle(tester);
  expect(find.text(RoutineStrings.startsOn), findsOneWidget);
  await tapText(tester, TaskStrings.continueLabel);
  await tapText(tester, TaskStrings.continueLabel);
  expect(find.text(RoutineStrings.newRoutine), findsOneWidget);
}

Future<void> _tapLabel(WidgetTester tester, Pattern label) async {
  final target = find.bySemanticsLabel(label).first;
  await tester.ensureVisible(target);
  await settle(tester);
  await tester.tap(target);
  await settle(tester);
}

void main() {
  testWidgets('C4 to C7 creates a daily rotation between all members', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await _openRoutineStep(tester);
    expect(find.text(RoutineStrings.rotationOrder), findsOneWidget);
    await tapText(
      tester,
      RoutineStrings.frequencyLabel(RoutineFrequency.daily),
    );
    await tapText(tester, RoutineStrings.createRoutine);

    final create = _writes(screen).single;
    expect(create.path, _routinesPath);
    expect(create.headers['Idempotency-Key'], isNotEmpty);
    final body = requestBody(create);
    expect(body['title'], 'Sacar la basura');
    expect(body['category_key'], 'laundry');
    expect(body['estimated_duration_minutes'], 35);
    expect(body['recurrence'], {'frequency': 'daily'});
    expect(body['starts_on'], todayIso());
    expect(body['ends_on'], isNull);
    expect(body['assignment'], {
      'mode': 'rotating',
      'member_ids': ['user-1', 'user-2'],
    });
    expect(screen.location, '/tasks');
  });

  testWidgets('C7 leaves a member out of the rotation and asks for two', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await _openRoutineStep(tester);
    await _tapLabel(tester, '2. Pablo');
    await tapText(tester, RoutineStrings.createRoutine);

    expect(find.text(RoutineStrings.needRotation), findsOneWidget);
    expect(_writes(screen), isEmpty);
  });

  testWidgets('C7 saves the adjusted destination when moving a member down', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await _openRoutineStep(tester);
    final rotation = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    rotation.onReorderItem!(0, 1);
    await settle(tester);
    expect(find.bySemanticsLabel('1. Pablo'), findsOneWidget);
    await tapText(
      tester,
      RoutineStrings.frequencyLabel(RoutineFrequency.daily),
    );
    await tapText(tester, RoutineStrings.createRoutine);

    final body = requestBody(_writes(screen).single);
    expect(body['assignment'], {
      'mode': 'rotating',
      'member_ids': ['user-2', 'user-1'],
    });
  });

  testWidgets('C7 saves the rotation after moving a member up', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await _openRoutineStep(tester);
    expect(find.bySemanticsLabel('2. Pablo'), findsOneWidget);
    final rotation = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    rotation.onReorderItem!(1, 0);
    await settle(tester);

    expect(find.bySemanticsLabel('1. Pablo'), findsOneWidget);
    expect(_writes(screen), isEmpty);
    await tapText(
      tester,
      RoutineStrings.frequencyLabel(RoutineFrequency.daily),
    );
    await tapText(tester, RoutineStrings.createRoutine);

    final create = _writes(screen).single;
    expect(create.path, _routinesPath);
    expect(requestBody(create)['assignment'], {
      'mode': 'rotating',
      'member_ids': ['user-2', 'user-1'],
    });
  });

  testWidgets('C7 alternates between the two chosen people', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await _openRoutineStep(tester);
    await _tapLabel(
      tester,
      RegExp(RoutineStrings.distributionLabel(RoutineDistribution.alternating)),
    );
    await tapText(tester, RoutineStrings.createRoutine);
    expect(find.text(RoutineStrings.needTwo), findsOneWidget);

    await _tapLabel(tester, 'Pablo');
    await _tapLabel(tester, 'Marta');
    await tapText(tester, RoutineStrings.createRoutine);

    final body = requestBody(_writes(screen).single);
    expect(body['assignment'], {
      'mode': 'rotating',
      'member_ids': ['user-2', 'user-1'],
    });
  });

  testWidgets('C7 lets members only create fixed routines for themselves', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(role: 'member'),
    );

    await _openRoutineStep(tester);
    expect(find.text(RoutineStrings.onlyAdminsRotate), findsOneWidget);
    expect(find.text('Pablo'), findsNothing);
    await _tapLabel(
      tester,
      RegExp(RoutineStrings.distributionLabel(RoutineDistribution.rotating)),
    );
    expect(find.text(RoutineStrings.rotationOrder), findsNothing);
    await tapText(tester, RoutineStrings.createRoutine);

    final body = requestBody(_writes(screen).single);
    expect(body['assignment'], {
      'mode': 'fixed',
      'member_ids': ['user-1'],
    });
  });

  testWidgets('C12 ends the routine of a repeated task', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        detail: {...taskJson(), 'origin': 'routine', 'routine_id': 'routine-1'},
        onWrite: (_) => ResponseBody.fromString('', 204),
      ),
    );

    await tester.tap(find.bySemanticsLabel(TaskStrings.moreActions));
    await settle(tester);
    await tester.tap(find.textContaining(RoutineStrings.endRoutine).first);
    await settle(tester);
    expect(find.text(RoutineStrings.endTitle('Poner la lavadora')), findsOne);
    await tapText(tester, RoutineStrings.endConfirm);

    final end = _writes(screen).single;
    expect(end.method, 'DELETE');
    expect(end.path, '$_routinesPath/routine-1');
  });

  test('routine drafts map the recurrence and its start day', () {
    final details = TaskDetails(
      title: ' Regar ',
      categoryKey: 'garden',
      dueDate: DateTime(2027, 1, 31),
      dueTime: '08:00',
      estimatedDurationMinutes: 10,
      effort: 1,
      mentalLoad: 1,
    );

    final weekly = RoutineDraft(
      details: details,
      frequency: RoutineFrequency.weekly,
      weekdays: const {4, 0, 2},
      endsOn: DateTime(2027, 6, 30),
      distribution: RoutineDistribution.free,
      memberIds: const ['ignored'],
    ).toRequest();
    final monthly = RoutineDraft(
      details: details,
      frequency: RoutineFrequency.monthly,
      distribution: RoutineDistribution.fixed,
      memberIds: const ['user-1'],
    ).toRequest();
    final interval = RoutineDraft(
      details: details,
      frequency: RoutineFrequency.interval,
      intervalDays: 3,
      distribution: RoutineDistribution.fixed,
      memberIds: const ['user-1'],
    ).toRequest();

    expect(weekly['title'], 'Regar');
    expect(weekly['due_time'], '08:00');
    expect(weekly['starts_on'], '2027-01-31');
    expect(weekly['ends_on'], '2027-06-30');
    expect(weekly['recurrence'], {
      'frequency': 'weekly',
      'weekdays': [0, 2, 4],
    });
    expect(weekly['assignment'], {'mode': 'free', 'member_ids': <String>[]});
    expect(monthly['recurrence'], {'frequency': 'monthly', 'day_of_month': 31});
    expect(interval['recurrence'], {
      'frequency': 'interval',
      'interval_days': 3,
    });
  });
}
