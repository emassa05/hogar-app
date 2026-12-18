import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/swaps/presentation/screens/swap_request_screen.dart';
import 'package:hogar_app/features/swaps/presentation/swap_strings.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:hogar_app/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:hogar_app/features/tasks/presentation/task_strings.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _swapsPath = '/households/household-1/swap-requests';

Map<String, dynamic> _pablo() => personJson(id: 'user-2', name: 'Pablo');

Map<String, dynamic> _mine() => taskJson(
  title: 'Compra semanal',
  participations: [participationJson(assignee: personJson())],
);

Map<String, dynamic> _theirs() => taskJson(
  id: 'task-2',
  title: 'Limpiar el baño',
  participations: [
    participationJson(id: 'participation-2', assignee: _pablo()),
  ],
);

Map<String, dynamic> _swapJson({
  String status = 'pending',
  Map<String, dynamic>? requester,
  Map<String, dynamic>? recipient,
}) => {
  'id': 'swap-1',
  'type': 'swap',
  'status': status,
  'requester': requester ?? personJson(),
  'recipient': recipient ?? _pablo(),
  'offered': {
    'task_id': 'task-1',
    'participation_id': 'participation-1',
    'title': 'Compra semanal',
    'due_date': todayIso(),
    'assignee': requester ?? personJson(),
  },
  'requested': {
    'task_id': 'task-2',
    'participation_id': 'participation-2',
    'title': 'Limpiar el baño',
    'due_date': todayIso(),
    'assignee': recipient ?? _pablo(),
  },
  'message': 'El sábado tengo médico, ¿te va el cambio?',
  'cancellation_reason': null,
  'created_at': DateTime.now().toUtc().toIso8601String(),
  'resolved_at': null,
  'resolved_by': null,
};

HttpResponder _responder({
  bool hasCandidates = true,
  Map<String, dynamic>? swap,
  List<Map<String, dynamic>> incoming = const [],
  ResponseBody Function(RequestOptions)? onWrite,
}) => (request) async {
  if (request.method != 'GET') {
    if (onWrite != null) return onWrite(request);
    return jsonResponse(swap ?? _swapJson(), 201);
  }
  if (request.path == _swapsPath) {
    return jsonResponse({'items': incoming, 'next_cursor': null});
  }
  if (request.path.startsWith('$_swapsPath/')) {
    return jsonResponse(swap ?? _swapJson());
  }
  if (request.path == '/households/household-1/tasks') {
    return jsonResponse(taskPageJson([_mine(), if (hasCandidates) _theirs()]));
  }
  if (request.path.endsWith('/comments')) {
    return jsonResponse({'items': <Object>[], 'next_cursor': null});
  }
  if (request.path == '/households/household-1') {
    return jsonResponse(householdJson());
  }
  if (request.path == '/catalog/task-categories') {
    return jsonResponse(categoriesJson());
  }
  return jsonResponse(_mine());
};

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
    .toList();

void main() {
  testWidgets('swap menu explains why there are no candidates', (tester) async {
    await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(hasCandidates: false),
    );
    await tester.tap(find.bySemanticsLabel(TaskStrings.moreActions));
    await settle(tester);
    await tapText(tester, SwapStrings.propose);
    expect(find.text(SwapStrings.noCandidates), findsOneWidget);
    expect(find.text(SwapStrings.send), findsNothing);
  });
  testWidgets('C9 proposes swapping my task for another person task', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(),
    );

    await tester.tap(find.bySemanticsLabel(TaskStrings.moreActions));
    await settle(tester);
    await tapText(tester, SwapStrings.propose);
    expect(find.text(SwapStrings.youGive), findsOneWidget);
    expect(find.text(SwapStrings.chooseHint(1)), findsOneWidget);

    await tapText(tester, SwapStrings.send);
    expect(find.text(SwapStrings.chooseTask), findsOneWidget);
    expect(_writes(screen), isEmpty);

    await tapText(tester, SwapStrings.chooseTask);
    await tapText(tester, 'Limpiar el baño');
    expect(find.text(SwapStrings.gives('Pablo')), findsOneWidget);
    await tester.enterText(
      find.byType(EditableText).last,
      ' El sábado tengo médico ',
    );
    await settle(tester);
    await tapText(tester, SwapStrings.send);

    final create = _writes(screen).single;
    expect(create.path, _swapsPath);
    expect(create.headers['Idempotency-Key'], isNotEmpty);
    expect(requestBody(create), {
      'type': 'swap',
      'offered_participation_id': 'participation-1',
      'requested_participation_id': 'participation-2',
      'message': 'El sábado tengo médico',
    });
    expect(screen.location, '/tasks/swaps/swap-1');
  });

  testWidgets('C10 lets the requester cancel the proposal', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const SwapRequestScreen(householdId: 'household-1', swapId: 'swap-1'),
      _responder(onWrite: (_) => jsonResponse(_swapJson(status: 'cancelled'))),
    );

    expect(find.text(SwapStrings.waitingFor('Pablo')), findsOneWidget);
    expect(find.text(SwapStrings.accept), findsNothing);
    await tapText(tester, SwapStrings.cancel);

    expect(_writes(screen).single.path, '$_swapsPath/swap-1/cancel');
  });

  testWidgets('C10 lets the recipient accept the swap', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const SwapRequestScreen(householdId: 'household-1', swapId: 'swap-1'),
      _responder(
        swap: _swapJson(requester: _pablo(), recipient: personJson()),
        onWrite: (_) => jsonResponse(_swapJson(status: 'accepted')),
      ),
    );

    expect(find.text(SwapStrings.proposedBy('Pablo')), findsOneWidget);
    expect(find.text(SwapStrings.cancel), findsNothing);
    expect(find.text(SwapStrings.decline), findsOneWidget);
    await tapText(tester, SwapStrings.accept);

    final accept = _writes(screen).single;
    expect(accept.path, '$_swapsPath/swap-1/accept');
    expect(accept.headers['Idempotency-Key'], isNotEmpty);
  });

  testWidgets('C1 shows incoming proposals above the task list', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const TasksScreen(householdId: 'household-1'),
      _responder(
        incoming: [_swapJson(requester: _pablo(), recipient: personJson())],
      ),
    );

    expect(find.text(SwapStrings.proposedBy('Pablo')), findsOneWidget);
    await tapText(tester, SwapStrings.view);

    expect(screen.location, '/tasks/swaps/swap-1');
  });
}
