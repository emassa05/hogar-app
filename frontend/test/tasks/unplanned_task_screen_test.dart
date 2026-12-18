import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:hogar_app/features/tasks/presentation/screens/unplanned_task_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _unplannedPath = '/households/household-1/unplanned-tasks';

ResponseBody _similar() => jsonResponse({
  'error': {
    'code': 'SIMILAR_TASKS_FOUND',
    'message': 'There are similar tasks around that date.',
    'details': {
      'similar_tasks': [
        {
          'task_id': 'task-9',
          'title': 'Arreglar la llave',
          'date': todayIso(),
          'assignees': [personJson()],
        },
      ],
    },
    'request_id': 'request-1',
  },
}, 409);

HttpResponder _responder({ResponseBody Function(RequestOptions)? onWrite}) =>
    (request) async {
      if (request.method != 'GET') {
        if (onWrite != null) return onWrite(request);
        return jsonResponse(
          taskJson(id: 'unplanned', status: 'completed'),
          201,
        );
      }
      if (request.path == '/catalog/task-categories') {
        return jsonResponse(categoriesJson());
      }
      if (request.path == '/households/household-1') {
        return jsonResponse(householdJson());
      }
      return jsonResponse(taskPageJson(const []));
    };

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
    .toList();

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(
    find.byType(EditableText).first,
    'Limpiar lo que tiró el perro',
  );
  await settle(tester);
  await tapText(tester, TaskStrings.chooseCategory);
  await tapText(tester, 'Ropa');
}

void main() {
  testWidgets('C8 registers a done task for today', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const UnplannedTaskScreen(householdId: 'household-1'),
      _responder(),
    );

    await tapText(tester, TaskStrings.registerDone);
    expect(find.text(TaskStrings.titleRequired), findsOneWidget);
    expect(find.text(TaskStrings.categoryRequired), findsOneWidget);
    expect(_writes(screen), isEmpty);

    await _fill(tester);
    await tester.tap(find.bySemanticsLabel('${TaskStrings.effort} 4'));
    await settle(tester);
    await tapText(tester, TaskStrings.registerDone);

    final create = _writes(screen).single;
    expect(create.path, _unplannedPath);
    expect(create.headers['Idempotency-Key'], isNotEmpty);
    expect(requestBody(create), {
      'title': 'Limpiar lo que tiró el perro',
      'category_key': 'laundry',
      'performed_on': todayIso(),
      'actual_duration_minutes': 20,
      'effort': 4,
      'mental_load': 1,
      'confirm_despite_similar': false,
    });
    expect(screen.location, '/tasks');
  });

  testWidgets('C8 asks before registering a task similar to others', (
    tester,
  ) async {
    var attempts = 0;
    final screen = await pumpN2Screen(
      tester,
      const UnplannedTaskScreen(householdId: 'household-1'),
      _responder(
        onWrite: (_) => attempts++ == 0
            ? _similar()
            : jsonResponse(taskJson(id: 'unplanned'), 201),
      ),
    );

    await _fill(tester);
    await tapText(tester, TaskStrings.registerDone);

    expect(find.text(TaskStrings.similarTitle), findsOneWidget);
    expect(find.text('Arreglar la llave'), findsOneWidget);
    await tapText(tester, TaskStrings.registerAnyway);

    final [first, second] = _writes(screen);
    expect(requestBody(first)['confirm_despite_similar'], false);
    expect(requestBody(second)['confirm_despite_similar'], true);
    expect(
      second.headers['Idempotency-Key'],
      isNot(first.headers['Idempotency-Key']),
    );
    expect(screen.location, '/tasks');
  });

  testWidgets('C4 links to registering an unplanned task', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskFormScreen(householdId: 'household-1'),
      _responder(),
    );

    await tapText(tester, TaskStrings.unplannedEntry);

    expect(screen.location, '/tasks/unplanned');
  });
}
