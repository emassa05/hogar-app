import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/load/data/load_remote_data_source.dart';
import 'package:hogar_app/features/load/data/load_repository_impl.dart';
import 'package:hogar_app/features/load/domain/household_event.dart';
import 'package:hogar_app/features/load/presentation/load_strings.dart';
import 'package:hogar_app/features/load/presentation/screens/load_history_screen.dart';
import 'package:hogar_app/features/tasks/domain/task_entities.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import 'load_fixtures.dart';

Map<String, dynamic> eventJson(
  String id, {
  String type = 'completed',
  String? actor = 'Iván Ríos',
  String title = 'Lavar platos',
  bool deleted = false,
}) => {
  'id': id,
  'type': type,
  'actor': actor == null
      ? null
      : {
          'user_id': 'ivan',
          'display_name': actor,
          'avatar': 'peach',
          'is_active': true,
        },
  'occurred_at': '2026-03-18T17:05:00Z',
  'data': <String, Object?>{},
  'task': {'id': 'task-$id', 'title': title, 'is_deleted': deleted},
};

HttpResponder activityResponder({
  required List<Uri> log,
  Map<String?, Map<String, dynamic>> pages = const {},
  int failures = 0,
}) {
  var remainingFailures = failures;
  return (request) async {
    final uri = request.uri;
    if (uri.path.endsWith('/statistics')) return jsonResponse(statisticsJson());
    if (!uri.path.endsWith('/history')) return jsonResponse(loadJson());
    log.add(uri);
    if (remainingFailures > 0) {
      remainingFailures--;
      return apiError('internal_error', 500);
    }
    return jsonResponse(
      pages[uri.queryParameters['cursor']] ??
          {'items': <Object?>[], 'next_cursor': null},
    );
  };
}

void main() {
  test('maps every event type and sends the filters', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    addTearDown(dio.close);
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse({
        'items': [
          eventJson('1', type: 'handed_over'),
          eventJson('2', type: 'comment_moderated', actor: null),
          eventJson('3', type: 'archived', deleted: true),
        ],
        'next_cursor': 'next',
      }),
    );
    dio.httpClientAdapter = adapter;
    final page = (await LoadRepositoryImpl(LoadRemoteDataSource(dio)).history(
      'household-1',
      from: DateTime(2026, 3, 2),
      to: DateTime(2026, 3, 22),
      userId: 'ivan',
      kind: ActivityKind.assignments,
      cursor: 'abc',
    )).valueOrThrow;
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/households/household-1/history');
    expect(request.uri.queryParameters, {
      'from': '2026-03-02',
      'to': '2026-03-22',
      'user_id': 'ivan',
      'types': 'assigned,taken,released,swapped,handed_over',
      'cursor': 'abc',
    });
    expect(page.nextCursor, 'next');
    expect(page.items.map((event) => event.type), [
      TaskEventType.handedOver,
      TaskEventType.commentModerated,
      TaskEventType.unknown,
    ]);
    expect(page.items[1].actor, isNull);
    expect(page.items[2].taskDeleted, isTrue);
    expect(
      TaskEventType.values.map(LoadStrings.eventType).toSet(),
      hasLength(TaskEventType.values.length),
    );
    expect(LoadStrings.eventType(TaskEventType.handedOver), 'Tarea cedida');
  });

  test('every known type belongs to exactly one kind', () {
    final grouped = [for (final kind in ActivityKind.values) ...kind.types];
    expect(grouped.toSet(), hasLength(grouped.length));
    expect(
      grouped.toSet(),
      TaskEventType.values.toSet()..remove(TaskEventType.unknown),
    );
  });

  testWidgets('D4 lists the activity and loads older pages', (tester) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      activityResponder(
        log: log,
        pages: {
          null: {
            'items': [eventJson('1'), eventJson('2', actor: null)],
            'next_cursor': 'page-2',
          },
          'page-2': {
            'items': [eventJson('3', title: 'Sacar la basura')],
            'next_cursor': null,
          },
        },
      ),
    );
    await tester.ensureVisible(find.text(LoadStrings.olderActivity));
    expect(find.text('Lavar platos'), findsNWidgets(2));
    expect(
      find.textContaining('Tarea realizada · Iván Ríos ·'),
      findsOneWidget,
    );
    expect(find.textContaining('Tarea realizada · Automático ·'), findsOne);
    await tapText(tester, LoadStrings.olderActivity);
    expect(log.last.queryParameters['cursor'], 'page-2');
    expect(find.text('Sacar la basura'), findsOneWidget);
    expect(find.text(LoadStrings.olderActivity), findsNothing);
  });

  testWidgets('D4 filters the activity by member and kind', (tester) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      activityResponder(log: log),
    );
    expect(find.text(LoadStrings.noActivity), findsOneWidget);
    expect(log.single.queryParameters.containsKey('user_id'), isFalse);
    await tapText(tester, 'Iván');
    expect(log.last.queryParameters['user_id'], 'ivan');
    await tapText(tester, 'Realizadas');
    expect(log.last.queryParameters, containsPair('types', 'completed'));
    expect(log.last.queryParameters['user_id'], 'ivan');
    expect(find.text(LoadStrings.noActivityFiltered), findsOneWidget);
    await tapText(tester, LoadStrings.allMembers);
    expect(log.last.queryParameters.containsKey('user_id'), isFalse);
  });

  testWidgets('D4 retries the activity after an error', (tester) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      activityResponder(
        log: log,
        failures: 1,
        pages: {
          null: {
            'items': [eventJson('1')],
            'next_cursor': null,
          },
        },
      ),
    );
    await tapText(tester, 'Reintentar');
    expect(log, hasLength(2));
    expect(find.text('Lavar platos'), findsOneWidget);
  });
}
