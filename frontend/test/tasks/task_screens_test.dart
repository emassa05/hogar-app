import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/router/route_names.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:hogar_app/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../load/load_fixtures.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _tasksPath = '/households/household-1/tasks';

HttpResponder _responder({
  List<Map<String, dynamic>> overdue = const [],
  List<Map<String, dynamic>> upcoming = const [],
  Map<String, dynamic>? detail,
  ResponseBody Function(RequestOptions)? onWrite,
}) => (request) async {
  if (request.method != 'GET') {
    if (onWrite != null) return onWrite(request);
    return jsonResponse(detail ?? taskJson());
  }
  if (request.path.endsWith('/load')) {
    return jsonResponse(
      loadJson(
        members: [
          memberLoadJson(id: 'user-1', name: 'Ana', share: 12, capacity: 16),
        ],
      ),
    );
  }
  if (request.path == _tasksPath) {
    final status = request.queryParameters['status'];
    return jsonResponse(taskPageJson(status == 'overdue' ? overdue : upcoming));
  }
  if (request.path.startsWith('$_tasksPath/')) {
    return jsonResponse(detail ?? taskJson());
  }
  if (request.path == '/catalog/task-categories') {
    return jsonResponse(categoriesJson());
  }
  if (request.path == '/households/household-1') {
    return jsonResponse(householdJson());
  }
  return jsonResponse(<String, dynamic>{});
};

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
    .toList();

void main() {
  testWidgets('tomorrow rows show only the exact time when available', (
    tester,
  ) async {
    final now = DateTime.now();
    final tomorrow = isoDate(DateTime(now.year, now.month, now.day + 1));
    await pumpN2Screen(
      tester,
      const TasksScreen(householdId: 'household-1'),
      _responder(
        upcoming: [
          taskJson(dueDate: tomorrow, dueTime: '08:00'),
          taskJson(
            id: 'untimed',
            title: 'Regar',
            dueDate: tomorrow,
            dueTime: null,
          ),
        ],
      ),
    );
    expect(find.text('Mañana'), findsOneWidget);
    expect(find.text('mañana'), findsNothing);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Regar'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(find.text('–'), findsNothing);
  });
  testWidgets('C1 groups overdue and upcoming tasks and filters by tab', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TasksScreen(householdId: 'household-1'),
      _responder(
        overdue: [
          taskJson(
            id: 'late',
            title: 'Sacar el reciclaje',
            status: 'overdue',
            dueDate: '2020-01-01',
          ),
        ],
        upcoming: [taskJson()],
      ),
    );

    expect(find.text(TaskStrings.overdue), findsOneWidget);
    expect(find.text(TaskStrings.overdueTag), findsOneWidget);
    expect(find.text('Sacar el reciclaje'), findsOneWidget);
    expect(find.text('18:30'), findsNWidgets(2));
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('Poner la lavadora'), findsOneWidget);

    await tapText(tester, TaskStrings.mine);

    final lastList = screen.harness.adapter.requests.lastWhere(
      (request) => request.path == _tasksPath,
    );
    expect(lastList.queryParameters['assignee'], 'me');
  });

  testWidgets('C2 shows the empty state', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TasksScreen(householdId: 'household-1'),
      _responder(),
    );

    expect(find.text(TaskStrings.emptyTitle), findsOneWidget);
    await tapText(tester, TaskStrings.mine);
    await tapText(tester, TaskStrings.resetFilters);
    await tapText(tester, TaskStrings.createTask);
    expect(screen.location, '/tasks/new');
  });

  testWidgets('C18 takes a free task with an idempotency key', (tester) async {
    final free = taskJson(
      title: 'Regar las plantas',
      participations: [participationJson()],
    );
    final screen = await pumpN2Screen(
      tester,
      const TasksScreen(householdId: 'household-1'),
      _responder(upcoming: [free]),
    );

    expect(find.text(TaskStrings.unassignedTag), findsOneWidget);
    await tapText(tester, TaskStrings.take);
    expect(find.text(TaskStrings.takeTitle), findsOneWidget);
    await tapText(tester, 'Confirmar');

    final take = _writes(screen).single;
    expect(take.path, '$_tasksPath/task-1/participations/participation-1/take');
    expect(take.headers['Idempotency-Key'], isNotEmpty);
    expect(find.text(TaskStrings.takeTitle), findsNothing);
  });

  testWidgets('C11 completes my participation with the real duration', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(),
    );

    expect(find.text('Poner la lavadora'), findsOneWidget);
    await tapText(tester, TaskStrings.complete);
    expect(find.text('25 min'), findsWidgets);
    await tester.tap(find.bySemanticsLabel(TaskStrings.moreMinutes));
    await settle(tester);
    await tapText(tester, TaskStrings.register);

    final completion = _writes(screen).single;
    expect(completion.path, endsWith('/participation-1/completion'));
    expect(requestBody(completion), {'actual_duration_minutes': 30});
    expect(completion.headers['Idempotency-Key'], isNotEmpty);
  });

  testWidgets('C11 keeps the sheet open and shows the api error', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(onWrite: (_) => apiError('PARTICIPATION_NOT_AVAILABLE', 409)),
    );

    await tapText(tester, TaskStrings.complete);
    await tapText(tester, TaskStrings.register);

    expect(find.text(TaskStrings.completeTask), findsOneWidget);
    expect(
      find.text('Esta participación ya no está disponible.'),
      findsWidgets,
    );
  });

  testWidgets('C15 deletes the task from the actions menu', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(onWrite: (_) => ResponseBody.fromString('', 204)),
    );

    await tester.tap(find.bySemanticsLabel(TaskStrings.moreActions));
    await settle(tester);
    await tester.tap(find.textContaining(TaskStrings.deleteTask).first);
    await settle(tester);
    expect(find.text(TaskStrings.deleteTitle('Poner la lavadora')), findsOne);
    await tapText(tester, TaskStrings.deleteConfirm);

    final delete = _writes(screen).single;
    expect(delete.method, 'DELETE');
    expect(delete.path, '$_tasksPath/task-1');
  });

  testWidgets('closing a blank task skips confirmation', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );
    final close = find.bySemanticsLabel(TaskStrings.closeTask);
    final title = find.text(TaskStrings.newTask);
    final step = find.text('Paso 1 de 3');
    expect(tester.getRect(close).right, lessThan(tester.getRect(title).left));
    expect(tester.getRect(title).right, lessThan(tester.getRect(step).left));
    await tester.tap(close);
    await settle(tester);
    expect(screen.location, '/tasks');
  });
  testWidgets('system back and close protect unsaved input', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );
    await tester.enterText(find.byType(EditableText).last, 'Detalle');
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(TaskStrings.discardTitle), findsOneWidget);
    await tapText(tester, TaskStrings.keepEditing);
    expect(find.text('Detalle'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(TaskStrings.closeTask));
    await settle(tester);
    await tapText(tester, TaskStrings.discard);
    expect(screen.location, '/tasks');
  });
  testWidgets('C4 to C6 create a task assigned to me', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(onWrite: (_) => jsonResponse(taskJson(id: 'created'), 201)),
    );

    await tapText(tester, TaskStrings.continueLabel);
    expect(find.text(TaskStrings.titleRequired), findsOneWidget);
    expect(find.text(TaskStrings.categoryRequired), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'Limpiar');
    await settle(tester);
    await tapText(tester, TaskStrings.chooseCategory);
    await tapText(tester, 'Ropa');
    await tapText(tester, TaskStrings.continueLabel);

    expect(find.text(TaskStrings.weightTitle), findsOneWidget);
    await tapText(tester, '45 min');
    await tapText(tester, TaskStrings.continueLabel);

    expect(find.text(TaskStrings.whoTitle), findsOneWidget);
    expect(find.text('12 % de 16 %'), findsOneWidget);
    expect(find.text(TaskStrings.margin), findsOneWidget);
    await tapText(tester, TaskStrings.createTask);

    final create = _writes(screen).single;
    expect(create.path, _tasksPath);
    expect(create.headers['Idempotency-Key'], isNotEmpty);
    final body = requestBody(create);
    expect(body['title'], 'Limpiar');
    expect(body['category_key'], 'laundry');
    expect(body['estimated_duration_minutes'], 45);
    expect(body['kind'], 'individual');
    expect(body['assignee_user_ids'], ['user-1']);
    expect(screen.location, '/tasks/created');
    expect(find.text(RouteNames.taskDetail), findsOneWidget);
  });

  testWidgets('C13 sends only the changed fields with the version', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(detail: taskJson(version: 4)),
    );

    await tester.enterText(
      find.byType(EditableText).first,
      'Poner la secadora',
    );
    await settle(tester);
    await tapText(tester, TaskStrings.saveChanges);

    final update = _writes(screen).single;
    expect(update.method, 'PATCH');
    expect(requestBody(update), {'version': 4, 'title': 'Poner la secadora'});
  });
}
