import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/router/route_names.dart';
import 'package:hogar_app/core/widgets/avatar_circle.dart';
import 'package:hogar_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import '../load/load_fixtures.dart';
import '../notifications/notification_fixtures.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_fixtures.dart' show householdJson, memberJson;
import '../support/n2_screen_harness.dart';
import '../support/task_fixtures.dart' as tasks;
import 'dashboard_fixtures.dart';

HttpResponder respondWith(
  Map<String, dynamic> dashboard, {
  Map<String, dynamic>? load,
}) => (request) async {
  if (request.path == '/households/household-1') {
    return jsonResponse(
      householdJson()..['members'] = [memberJson()..['nickname'] = 'Mari'],
    );
  }
  if (request.uri.path.endsWith('/notifications')) {
    return jsonResponse(notificationPageJson([], unreadCount: 0));
  }
  if (request.uri.path.endsWith('/load')) {
    return load == null ? apiError('NOT_FOUND', 404) : jsonResponse(load);
  }
  return jsonResponse(dashboard);
};

void main() {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  final busy = dashboardJson(
    overdue: [
      taskJson(
        id: 'late',
        title: 'Sacar el reciclaje',
        category: 'maintenance',
        due: yesterday,
        time: '19:00',
        status: 'overdue',
        minutes: 10,
      ),
    ],
    today: [
      taskJson(
        id: 'dinner',
        title: 'Cocinar la cena',
        category: 'food',
        time: '20:00',
        minutes: 45,
      ),
      taskJson(id: 'laundry', title: 'Poner la lavadora', time: '18:30'),
    ],
    available: [
      taskJson(
        id: 'plants',
        title: 'Regar las plantas',
        time: '19:00',
        minutes: 15,
        free: true,
      ),
    ],
  );

  for (final title in [
    'Sacar el reciclaje',
    'Poner la lavadora',
    'Cocinar la cena',
  ]) {
    testWidgets('B1 opens the detail for $title', (tester) async {
      await pumpN2Screen(tester, const DashboardScreen(), respondWith(busy));
      await tapText(tester, title);
      expect(find.text(RouteNames.taskDetail), findsOneWidget);
    });
  }

  testWidgets('B1 opens the take confirmation for a free participation', (
    tester,
  ) async {
    await pumpN2Screen(tester, const DashboardScreen(), (request) async {
      if (request.uri.path.endsWith('/tasks/plants')) {
        return jsonResponse(
          tasks.taskJson(
            id: 'plants',
            participations: [tasks.participationJson()],
          ),
        );
      }
      return respondWith(busy)(request);
    });
    await tester.ensureVisible(find.text('Regar las plantas'));
    await tester.pump();
    expect(find.text('Tomar'), findsNothing);
    final take = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Regar las plantas')),
    );
    expect(take.hint, 'Tomar tarea');
    expect(take.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(take.rect.height, greaterThanOrEqualTo(48));
    await tapText(tester, 'Regar las plantas');
    expect(find.text('¿Seguro que quieres tomar esta tarea?'), findsOneWidget);
  });

  testWidgets('B1 shows my week and the task sections', (tester) async {
    await pumpN2Screen(tester, const DashboardScreen(), respondWith(busy));
    expect(find.text('Hola, Mari'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AvatarCircle &&
            widget.name == 'Mari' &&
            widget.size == 44,
      ),
      findsOneWidget,
    );
    expect(find.text('4 h 40'), findsOneWidget);
    expect(find.text('3 h 20 hechas · 7 de 10 tareas'), findsOneWidget);
    expect(find.text('Acordado 30 %'), findsOneWidget);
    expect(find.text('Atrasada'), findsOneWidget);
    expect(find.text('Ayer 19:00'), findsOneWidget);
    expect(find.text('Tarea actual'), findsOneWidget);
    expect(find.text('Hoy 18:30'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Regar las plantas'), 200);
    expect(find.text('Tareas de hoy'), findsOneWidget);
    expect(find.text('1 h 10'), findsOneWidget);
    expect(find.text('Disponibles para tomar'), findsOneWidget);
    expect(find.text('Sin responsable'), findsOneWidget);
  });

  testWidgets('B1 picks the earliest pending task of today as current', (
    tester,
  ) async {
    await pumpN2Screen(tester, const DashboardScreen(), respondWith(busy));
    final current = tester.getTopLeft(find.text('Poner la lavadora')).dy;
    final later = tester.getTopLeft(find.text('Cocinar la cena')).dy;
    expect(current, lessThan(later));
  });

  testWidgets('B1 opens the load tab from my week', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(busy),
    );
    await tapText(tester, 'Ver detalle');
    expect(screen.location, '/load');
    expect(find.text(RouteNames.load), findsOneWidget);
  });

  testWidgets('B3 invites admins to use a template when nothing is pending', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(dashboardJson()),
    );
    expect(find.text('Hoy no hay nada pendiente'), findsOneWidget);
    await tapText(tester, 'Usar una plantilla');
    expect(screen.location, '/households/household-1/templates');
  });

  testWidgets('B3 hides templates from members', (tester) async {
    await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(dashboardJson(role: 'member')),
    );
    expect(find.text('Hoy no hay nada pendiente'), findsOneWidget);
    expect(find.text('Usar una plantilla'), findsNothing);
  });

  testWidgets('B2 flags the load tab when the week is out of balance', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(busy, load: loadJson()),
    );
    expect(loadAlertDot(), findsOneWidget);
  });

  testWidgets('B3 confirms a balanced week', (tester) async {
    await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(
        dashboardJson(),
        load: loadJson(
          members: [
            memberLoadJson(
              id: 'marta',
              name: 'Marta',
              share: 30,
              deviation: 0,
              imbalanced: false,
            ),
          ],
        ),
      ),
    );
    await tester.scrollUntilVisible(find.text('Reparto equilibrado'), 200);
    expect(
      find.textContaining('Nadie se desvía más de 5 puntos'),
      findsOneWidget,
    );
    expect(loadAlertDot(), findsNothing);
  });

  testWidgets('B4 shows a skeleton while the panel loads', (tester) async {
    final pending = Completer<ResponseBody>();
    await pumpN2Screen(
      tester,
      const DashboardScreen(),
      (request) => request.uri.path.endsWith('/dashboard')
          ? pending.future
          : Future.value(jsonResponse(notificationPageJson([]))),
    );
    expect(find.text('Cargando el panel del hogar…'), findsOneWidget);
    pending.complete(jsonResponse(dashboardJson()));
    await settle(tester);
    expect(find.text('Hoy no hay nada pendiente'), findsOneWidget);
  });

  testWidgets('the panel offers a retry when it cannot load', (tester) async {
    var calls = 0;
    await pumpN2Screen(tester, const DashboardScreen(), (request) async {
      if (!request.uri.path.endsWith('/dashboard')) {
        return jsonResponse(notificationPageJson([]));
      }
      calls++;
      return calls == 1
          ? apiError('SERVICE_UNAVAILABLE', 503)
          : jsonResponse(dashboardJson());
    });
    await tapText(tester, 'Reintentar');
    expect(find.text('Hoy no hay nada pendiente'), findsOneWidget);
  });

  testWidgets('B1 lays out at 200 percent text', (tester) async {
    await pumpN2Screen(
      tester,
      const DashboardScreen(),
      respondWith(busy),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
