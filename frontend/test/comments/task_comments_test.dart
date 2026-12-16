import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/comments/presentation/comment_strings.dart';
import 'package:hogar_app/features/tasks/presentation/screens/task_detail_screen.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';

const _commentsPath = '/households/household-1/tasks/task-1/comments';

Map<String, dynamic> _commentJson({
  String id = 'comment-1',
  String text = 'Dejé el detergente nuevo en el armario de arriba.',
  Map<String, dynamic>? author,
  String status = 'visible',
}) => {
  'id': id,
  'author': author ?? personJson(id: 'user-2', name: 'Pablo'),
  'status': status,
  'text': status == 'moderated' ? null : text,
  'photos': <Object>[],
  'created_at': DateTime.now().toUtc().toIso8601String(),
  'edited_at': null,
  'moderation': null,
};

HttpResponder _responder(
  List<Map<String, dynamic>> comments, {
  ResponseBody Function(RequestOptions)? onWrite,
  String role = 'admin',
}) => (request) async {
  if (request.method != 'GET') {
    if (onWrite != null) return onWrite(request);
    return jsonResponse(<String, dynamic>{}, 204);
  }
  if (request.path == _commentsPath) {
    return jsonResponse({'items': comments, 'next_cursor': null});
  }
  if (request.path == '/households/household-1') {
    return jsonResponse(householdJson(role: role));
  }
  return jsonResponse(taskJson());
};

List<RequestOptions> _writes(N2Screen screen) => screen.harness.adapter.requests
    .where((request) => request.method != 'GET')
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
  testWidgets('C3 lists comments and sends a new one', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(
        [_commentJson()],
        onWrite: (_) => jsonResponse(
          _commentJson(
            id: 'comment-2',
            text: 'Vale, tiendo yo.',
            author: personJson(),
          ),
          201,
        ),
      ),
    );

    await _scrollTo(tester, find.text(CommentStrings.placeholder));
    expect(find.text(CommentStrings.coordination), findsOneWidget);
    expect(
      find.text('Dejé el detergente nuevo en el armario de arriba.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).last, '  Vale, tiendo yo. ');
    await tester.tap(find.bySemanticsLabel(CommentStrings.send));
    await settle(tester);

    final create = _writes(screen).single;
    expect(create.path, _commentsPath);
    expect(create.headers['Idempotency-Key'], isNotEmpty);
    expect(Map.fromEntries((create.data as FormData).fields), {
      'text': 'Vale, tiendo yo.',
    });
    expect(find.text('Vale, tiendo yo.'), findsOneWidget);
  });

  testWidgets('C3 lets me delete my own comment', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder([
        _commentJson(text: 'Lo hago a la tarde', author: personJson()),
      ], role: 'member'),
    );

    await _scrollTo(tester, find.text('Lo hago a la tarde'));
    await tester.longPress(find.text('Lo hago a la tarde'));
    await settle(tester);
    expect(find.text(CommentStrings.moderate), findsNothing);
    await tapText(tester, CommentStrings.delete);

    final delete = _writes(screen).single;
    expect(delete.method, 'DELETE');
    expect(delete.path, '$_commentsPath/comment-1');
    expect(find.text('Lo hago a la tarde'), findsNothing);
  });

  testWidgets('C3 lets an admin hide another member comment', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder([
        _commentJson(),
      ], onWrite: (_) => jsonResponse(_commentJson(status: 'moderated'))),
    );

    await _scrollTo(
      tester,
      find.text('Dejé el detergente nuevo en el armario de arriba.'),
    );
    await tester.longPress(
      find.text('Dejé el detergente nuevo en el armario de arriba.'),
    );
    await settle(tester);
    expect(find.text(CommentStrings.edit), findsNothing);
    await tapText(tester, CommentStrings.moderate);
    await tester.enterText(find.byType(TextField).last, 'Contenido ofensivo');
    await settle(tester);
    await tapText(tester, CommentStrings.hide);

    final moderation = _writes(screen).single;
    expect(moderation.path, '$_commentsPath/comment-1/moderation');
    expect(requestBody(moderation), {'reason': 'Contenido ofensivo'});
    expect(find.text(CommentStrings.moderated), findsOneWidget);
  });

  testWidgets('C3 shows members without comments an empty state', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const TaskDetailScreen(householdId: 'household-1', taskId: 'task-1'),
      _responder(const []),
    );

    await _scrollTo(tester, find.text(CommentStrings.empty));
    expect(find.text(CommentStrings.empty), findsOneWidget);
  });
}
