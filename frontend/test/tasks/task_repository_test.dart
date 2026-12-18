import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/errors/api_error_code.dart';
import 'package:hogar_app/core/errors/app_exception.dart';
import 'package:hogar_app/core/result/result.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/tasks/data/task_remote_data_source.dart';
import 'package:hogar_app/features/tasks/data/task_repository_impl.dart';
import 'package:hogar_app/features/tasks/domain/task_entities.dart';
import 'package:hogar_app/features/tasks/domain/task_repository.dart';

import '../support/fake_http_adapter.dart';
import '../support/task_fixtures.dart';

void main() {
  late Dio dio;
  late TaskRepositoryImpl repository;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    repository = TaskRepositoryImpl(TaskRemoteDataSource(dio));
  });
  tearDown(() => dio.close());

  test('list sends filters as query parameters and maps tasks', () async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(
        taskPageJson([
          taskJson(participations: [participationJson()], status: 'overdue'),
        ], nextCursor: 'next'),
      ),
    );
    dio.httpClientAdapter = adapter;

    final page = (await repository.list(
      'household-1',
      TaskQuery(
        statuses: const {TaskStatus.pending, TaskStatus.completed},
        assignee: AssigneeFilter.free,
        dueFrom: DateTime(2026, 12, 7),
        dueTo: DateTime(2026, 12, 13),
        categoryKey: 'laundry',
      ),
      cursor: 'abc',
    )).valueOrThrow;

    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/households/household-1/tasks');
    expect(request.queryParameters, {
      'status': 'completed,pending',
      'assignee': 'free',
      'due_from': '2026-12-07',
      'due_to': '2026-12-13',
      'category_key': 'laundry',
      'cursor': 'abc',
      'limit': 100,
    });
    expect(page.nextCursor, 'next');
    final task = page.items.single;
    expect(task.status, TaskStatus.overdue);
    expect(task.hasFreeParticipation, isTrue);
    expect(task.dueTime, '18:30');
  });

  test('create and participation actions send idempotency keys', () async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(taskJson(), 200),
    );
    dio.httpClientAdapter = adapter;

    await repository.create(
      'household-1',
      TaskDraft(
        details: TaskDetails(
          title: '  Limpiar el baño ',
          description: '  ',
          categoryKey: 'cleaning',
          dueDate: DateTime(2026, 12, 12),
          dueTime: '12:00',
          estimatedDurationMinutes: 35,
          effort: 3,
          mentalLoad: 4,
          priority: TaskPriority.high,
        ),
        kind: TaskKind.shared,
        participantCount: 2,
        assigneeUserIds: const ['user-1'],
      ),
      'create-key',
    );
    expect(adapter.requests.last.headers['Idempotency-Key'], 'create-key');
    expect(requestBody(adapter.requests.last), {
      'title': 'Limpiar el baño',
      'description': null,
      'category_key': 'cleaning',
      'due_date': '2026-12-12',
      'due_time': '12:00',
      'estimated_duration_minutes': 35,
      'effort': 3,
      'mental_load': 4,
      'priority': 'high',
      'kind': 'shared',
      'participant_count': 2,
      'assignee_user_ids': ['user-1'],
    });

    await repository.take('household-1', 'task-1', 'p-1', 'take-key');
    expect(
      adapter.requests.last.uri.path,
      '/api/v1/households/household-1/tasks/task-1/participations/p-1/take',
    );
    expect(adapter.requests.last.headers['Idempotency-Key'], 'take-key');

    await repository.complete('household-1', 'task-1', 'p-1', 30, 'done-key');
    expect(adapter.requests.last.uri.path, endsWith('/p-1/completion'));
    expect(requestBody(adapter.requests.last), {'actual_duration_minutes': 30});
    expect(adapter.requests.last.headers['Idempotency-Key'], 'done-key');

    await repository.release('household-1', 'task-1', 'p-1');
    expect(adapter.requests.last.uri.path, endsWith('/p-1/release'));
  });

  test('update sends the version and delete maps api errors', () async {
    final adapter = FakeHttpAdapter((request) async {
      if (request.method == 'DELETE') {
        return apiError('TASK_NOT_FOUND', 404);
      }
      return jsonResponse(taskJson(version: 3));
    });
    dio.httpClientAdapter = adapter;

    final updated = (await repository.update('household-1', 'task-1', 2, {
      'title': 'Nuevo',
    })).valueOrThrow;
    expect(adapter.requests.last.method, 'PATCH');
    expect(requestBody(adapter.requests.last), {
      'version': 2,
      'title': 'Nuevo',
    });
    expect(updated.version, 3);

    final deleted = await repository.delete('household-1', 'task-1');
    expect(
      deleted,
      isA<Failure<void>>().having(
        (failure) => (failure.error as ApiException).code,
        'code',
        ApiErrorCode.taskNotFound,
      ),
    );
  });
}
