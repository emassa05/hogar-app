import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _tasksPath = '/households/household-1/tasks';

Map<String, dynamic> _household({String role = 'admin'}) => {
  ...householdJson(role: role),
  'members': [
    memberJson(role: role),
    memberJson(id: 'user-2', role: 'member', isMe: false),
  ],
};

HttpResponder _responder({
  required Map<String, dynamic> detail,
  String role = 'admin',
  ResponseBody Function(RequestOptions)? onWrite,
}) => (request) async {
  if (request.method != 'GET') {
    if (onWrite != null) return onWrite(request);
    return jsonResponse(detail);
  }
  if (request.path.startsWith('$_tasksPath/')) return jsonResponse(detail);
  if (request.path == '/households/household-1') {
    return jsonResponse(_household(role: role));
  }
  return jsonResponse(<String, dynamic>{});
};

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
    .toList();

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(TaskStrings.moreActions));
  await settle(tester);
}

void main() {
  testWidgets('C12 lets an admin reassign a task to another member', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        detail: taskJson(),
        onWrite: (_) => jsonResponse(
          taskJson(
            participations: [
              participationJson(assignee: personJson(id: 'user-2')),
            ],
          ),
        ),
      ),
    );

    await _openMenu(tester);
    await tapText(tester, TaskStrings.reassign);
    expect(find.text(TaskStrings.reassignTitle), findsOneWidget);
    expect(find.text(TaskStrings.currentAssignee), findsOneWidget);
    await tapText(tester, 'Pablo');
    await tapText(tester, TaskStrings.reassignConfirm);

    final write = _writes(screen).single;
    expect(write.method, 'PUT');
    expect(
      write.path,
      '$_tasksPath/task-1/participations/participation-1/assignee',
    );
    expect(write.data, {'user_id': 'user-2'});
    expect(find.text(TaskStrings.reassignTitle), findsNothing);
  });

  testWidgets('C12 can leave a participation free', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(detail: taskJson()),
    );

    await _openMenu(tester);
    await tapText(tester, TaskStrings.reassign);
    await tapText(tester, TaskStrings.leaveFree);
    await tapText(tester, TaskStrings.reassignConfirm);

    expect(_writes(screen).single.data, {'user_id': null});
  });

  testWidgets(
    'C12 picks the part and blocks members already in a shared task',
    (tester) async {
      final screen = await pumpN2Screen(
        tester,
        const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
        _responder(
          detail: taskJson(
            participations: [
              participationJson(id: 'part-marta', assignee: personJson()),
              participationJson(
                id: 'part-pablo',
                assignee: personJson(id: 'user-2', name: 'Pablo'),
              ),
            ],
          ),
        ),
      );

      await _openMenu(tester);
      await tapText(tester, TaskStrings.reassign);
      expect(find.text(TaskStrings.partOf('Marta')), findsOneWidget);
      expect(find.text(TaskStrings.alreadyParticipates), findsOneWidget);
      await tapText(tester, TaskStrings.partOf('Pablo'));
      await tapText(tester, TaskStrings.leaveFree);
      await tapText(tester, TaskStrings.reassignConfirm);

      expect(
        _writes(screen).single.path,
        '$_tasksPath/task-1/participations/part-pablo/assignee',
      );
    },
  );

  testWidgets('C12 hides reassignment from members', (tester) async {
    await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(detail: taskJson(), role: 'member'),
    );

    await _openMenu(tester);
    expect(find.text(TaskStrings.reassign), findsNothing);
  });
}
