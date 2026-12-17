import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/l10n/app_strings.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/tasks/data/task_remote_data_source.dart';
import 'package:hogar_app/features/tasks/data/task_repository_impl.dart';
import 'package:hogar_app/features/tasks/domain/task_entities.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _eventsPath = '/households/household-1/tasks/task-1/events';

Map<String, dynamic> _eventJson(
  String type, {
  String id = 'event-1',
  Map<String, dynamic>? actor,
  Map<String, dynamic> data = const {},
}) => {
  'id': id,
  'type': type,
  'actor': actor,
  'occurred_at': DateTime.now().toUtc().toIso8601String(),
  'data': data,
};

HttpResponder _responder(
  ResponseBody Function(RequestOptions request) events,
) => (request) async {
  if (request.path == _eventsPath) return events(request);
  if (request.path.endsWith('/comments')) {
    return jsonResponse({'items': <Object>[], 'next_cursor': null});
  }
  if (request.path == '/households/household-1') {
    return jsonResponse(householdJson());
  }
  return jsonResponse(taskJson());
};

List<RequestOptions> _eventRequests(N2Screen screen) => screen
    .harness
    .adapter
    .requests
    .where((request) => request.path == _eventsPath)
    .toList();

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await settle(tester);
}

void main() {
  test('events maps every backend type and the completion data', () async {
    const types = {
      'created': TaskEventType.created,
      'updated': TaskEventType.updated,
      'assigned': TaskEventType.assigned,
      'taken': TaskEventType.taken,
      'released': TaskEventType.released,
      'completed': TaskEventType.completed,
      'swapped': TaskEventType.swapped,
      'handed_over': TaskEventType.handedOver,
      'deleted': TaskEventType.deleted,
      'comment_moderated': TaskEventType.commentModerated,
      'something_new': TaskEventType.unknown,
    };
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    addTearDown(dio.close);
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse({
        'items': [
          for (final type in types.keys)
            _eventJson(
              type,
              id: type,
              actor: type == 'created' ? null : personJson(),
              data: type == 'completed'
                  ? {'actual_duration_minutes': 35, 'task_completed': true}
                  : const {},
            ),
        ],
        'next_cursor': 'next',
      }),
    );
    dio.httpClientAdapter = adapter;

    final page = (await TaskRepositoryImpl(
      TaskRemoteDataSource(dio),
    ).events('household-1', 'task-1', cursor: 'abc')).valueOrThrow;

    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1$_eventsPath');
    expect(request.queryParameters, {'cursor': 'abc'});
    expect(page.nextCursor, 'next');
    expect(page.items.map((event) => event.type), types.values);
    expect(page.items.first.actor, isNull);
    expect(page.items[1].actor?.displayName, 'Marta');
    final completed = page.items.firstWhere(
      (event) => event.type == TaskEventType.completed,
    );
    expect(completed.actualDurationMinutes, 35);
  });

  test('every event type has its own Spanish label', () {
    final labels = TaskEventType.values.map(TaskStrings.eventLabel).toSet();
    expect(labels, hasLength(TaskEventType.values.length));
  });

  testWidgets('task detail shows the history and loads older events', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        (request) => request.queryParameters['cursor'] == null
            ? jsonResponse({
                'items': [
                  _eventJson(
                    'taken',
                    actor: personJson(id: 'user-2', name: 'Pablo'),
                  ),
                ],
                'next_cursor': 'page-2',
              })
            : jsonResponse({
                'items': [
                  _eventJson(
                    'completed',
                    id: 'event-2',
                    actor: personJson(),
                    data: {'actual_duration_minutes': 35},
                  ),
                ],
                'next_cursor': null,
              }),
      ),
    );

    await _scrollTo(tester, find.text(TaskStrings.historyLoadMore));
    expect(find.text(TaskStrings.history), findsOneWidget);
    expect(find.text('Tomó la tarea'), findsOneWidget);
    expect(find.textContaining('Pablo · Hoy'), findsOneWidget);

    await tester.tap(find.text(TaskStrings.historyLoadMore));
    await settle(tester);

    expect(_eventRequests(screen).last.queryParameters, {'cursor': 'page-2'});
    expect(find.text('Completó la tarea'), findsOneWidget);
    expect(find.textContaining('35 min registrados'), findsOneWidget);
    expect(find.text(TaskStrings.historyLoadMore), findsNothing);
  });

  testWidgets('task detail shows an empty history message', (tester) async {
    await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        (_) => jsonResponse({'items': <Object>[], 'next_cursor': null}),
      ),
    );

    await _scrollTo(tester, find.text(TaskStrings.historyEmpty));
    expect(find.text(TaskStrings.historyEmpty), findsOneWidget);
  });

  testWidgets('task detail retries the history after an error', (tester) async {
    var failing = true;
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        (_) => failing
            ? jsonResponse({
                'error': {'code': 'INTERNAL', 'message': 'boom'},
              }, 500)
            : jsonResponse({
                'items': [_eventJson('created', actor: personJson())],
                'next_cursor': null,
              }),
      ),
    );

    final retry = find.text(AppStrings.retry);
    await _scrollTo(tester, retry);
    failing = false;
    await tester.tap(retry);
    await settle(tester);

    expect(_eventRequests(screen), hasLength(2));
    expect(find.text('Creó la tarea'), findsOneWidget);
  });
}
