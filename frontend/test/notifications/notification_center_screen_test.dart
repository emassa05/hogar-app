import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/router/route_names.dart';
import 'package:hogar_app/core/widgets/error_banner.dart';
import 'package:hogar_app/core/widgets/filter_pill.dart';
import 'package:hogar_app/features/notifications/presentation/screens/notification_center_screen.dart';
import 'package:hogar_app/features/notifications/presentation/widgets/notification_bell.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart';
import 'notification_fixtures.dart';

Future<void> tapFilter(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(FilterPill, label));
  await settle(tester);
}

void main() {
  final now = DateTime.now();
  final feed = notificationPageJson([
    notificationJson(
      id: 'swap',
      type: 'swap_request',
      title: 'Iván te propone un intercambio',
      body: 'Cambiar «Limpiar el baño» por tu «Compra semanal».',
      createdAt: now,
    ),
    notificationJson(id: 'due', createdAt: now),
    notificationJson(
      id: 'suggestion',
      type: 'suggestion_pending',
      title: 'Nueva sugerencia de reparto',
      body: 'El sistema detectó una concentración de carga en Iván.',
      createdAt: now,
    ),
    notificationJson(
      id: 'old',
      type: 'member_joined',
      title: 'Pablo se unió al hogar',
      body: 'Ya puede tomar tareas.',
      readAt: now.subtract(const Duration(days: 1)).toUtc().toIso8601String(),
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ]);

  Future<ResponseBody> respond(RequestOptions request) async {
    if (request.method == 'POST') return ResponseBody.fromString('', 204);
    return jsonResponse(feed);
  }

  testWidgets('B5 groups notices by day and filters by section', (
    tester,
  ) async {
    await pumpN2Screen(tester, const NotificationCenterScreen(), respond);
    expect(find.text('Avisos'), findsOneWidget);
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.text('Ayer'), findsOneWidget);
    expect(find.text('Iván te propone un intercambio'), findsOneWidget);
    expect(find.text('Pablo se unió al hogar'), findsOneWidget);

    await tapFilter(tester, 'Reparto');
    expect(find.text('Nueva sugerencia de reparto'), findsOneWidget);
    expect(find.text('Tarea atrasada'), findsNothing);
    expect(find.text('Pablo se unió al hogar'), findsNothing);

    await tapFilter(tester, 'Tareas');
    expect(find.text('Tarea atrasada'), findsOneWidget);
    expect(find.text('Iván te propone un intercambio'), findsOneWidget);
    expect(find.text('Nueva sugerencia de reparto'), findsNothing);
  });

  for (final (title, route) in [
    ('Iván te propone un intercambio', RouteNames.swapDetail),
    ('Nueva sugerencia de reparto', RouteNames.suggestionDetail),
  ]) {
    testWidgets('B5 opens $route', (tester) async {
      await pumpN2Screen(tester, const NotificationCenterScreen(), respond);
      await tapText(tester, title);
      expect(find.text(route), findsOneWidget);
    });
  }

  for (final (label, action, status) in [
    ('Aceptar', 'accept', 'accepted'),
    ('Rechazar', 'decline', 'declined'),
  ]) {
    testWidgets('B5 can $action a proposal and mark it read', (tester) async {
      final screen = await pumpN2Screen(
        tester,
        const NotificationCenterScreen(),
        (request) async {
          if (request.uri.path.endsWith('/swap-requests/swap-1/$action')) {
            return jsonResponse({
              'id': 'swap-1',
              'status': status,
              'type': 'handover',
              'requester': personJson(id: 'user-2', name: 'Iván'),
              'recipient': personJson(),
              'offered': {
                'task_id': 'task-1',
                'participation_id': 'part-1',
                'title': 'Compra semanal',
                'due_date': todayIso(),
              },
              'created_at': now.toIso8601String(),
            });
          }
          return respond(request);
        },
      );
      await tapText(tester, label);
      expect(find.text('Aceptar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      expect(
        screen.harness.adapter.requests
            .lastWhere((request) => request.method == 'POST')
            .uri
            .path,
        endsWith('/notifications/swap/read'),
      );
    });
  }

  testWidgets('B5 keeps the proposal actionable after a failed response', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const NotificationCenterScreen(),
      (request) async => request.method == 'POST'
          ? apiError('SERVICE_UNAVAILABLE', 503)
          : jsonResponse(feed),
    );
    await tapText(tester, 'Aceptar');
    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(find.text('Rechazar'), findsOneWidget);
    expect(
      screen.harness.adapter.requests
          .lastWhere((request) => request.method == 'POST')
          .uri
          .path,
      endsWith('/swap-requests/swap-1/accept'),
    );
  });

  testWidgets('B5 marks a notice as read when opened', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const NotificationCenterScreen(),
      respond,
    );
    await tapText(tester, 'Tarea atrasada');
    List<String> posts() => [
      for (final request in screen.harness.adapter.requests)
        if (request.method == 'POST') request.uri.path,
    ];
    expect(posts(), [endsWith('/notifications/due/read')]);

    expect(find.text(RouteNames.taskDetail), findsOneWidget);
    screen.router.pop();
    await settle(tester);
    await tapText(tester, 'Pablo se unió al hogar');
    expect(find.text(RouteNames.memberProfile), findsOneWidget);
    expect(posts(), hasLength(1));
  });

  testWidgets('B5 offers only settings when all notices are read', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const NotificationCenterScreen(),
      (_) async => jsonResponse(notificationPageJson([])),
    );
    await tester.tap(find.byTooltip('Más opciones'));
    await settle(tester);
    expect(find.text('Marcar todo como leído'), findsNothing);
    await tapText(tester, 'Configurar avisos');
    expect(find.text(RouteNames.notificationSettings), findsOneWidget);
  });

  testWidgets('B5 marks every notice as read from the options menu', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const NotificationCenterScreen(),
      respond,
    );
    await tester.tap(find.byTooltip('Más opciones'));
    await settle(tester);
    await tapText(tester, 'Marcar todo como leído');
    final request = screen.harness.adapter.requests.lastWhere(
      (request) => request.method == 'POST',
    );
    expect(request.uri.path, endsWith('/notifications/read-all'));
    expect(request.queryParameters, {'household_id': 'household-1'});
  });

  testWidgets('B5 keeps the notice unread when the server rejects it', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const NotificationCenterScreen(),
      (request) async => request.method == 'POST'
          ? apiError('SERVICE_UNAVAILABLE', 503)
          : jsonResponse(feed),
    );
    await tapText(tester, 'Tarea atrasada');
    screen.router.pop();
    await settle(tester);
    expect(find.byType(NotificationCenterScreen), findsOneWidget);
    expect(find.textContaining('Sin leer'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Sin leer. Tarea atrasada')),
      findsOneWidget,
    );
  });

  testWidgets('the bell announces unread notices', (tester) async {
    await pumpN2Screen(
      tester,
      const Center(child: NotificationBell()),
      (request) async => jsonResponse(notificationPageJson([], unreadCount: 3)),
    );
    expect(find.bySemanticsLabel('Abrir avisos, 3 sin leer'), findsOneWidget);
  });
}
