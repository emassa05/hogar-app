import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/widgets/app_tab_bar.dart';
import 'package:hogar_app/features/load/presentation/load_strings.dart';
import 'package:hogar_app/features/load/presentation/screens/load_breakdown_screen.dart';
import 'package:hogar_app/features/load/presentation/screens/load_screen.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import 'load_fixtures.dart';

Map<String, dynamic> breakdownItemJson({
  required String id,
  required String title,
  String date = '2026-03-18',
  double minutes = 30,
  int effort = 3,
  int mentalLoad = 3,
  double share = 1,
  String priority = 'medium',
}) => {
  'task_id': id,
  'title': title,
  'category_name': 'Limpieza',
  'date': date,
  'duration_minutes': minutes,
  'effort': effort,
  'mental_load': mentalLoad,
  'load_share': share,
  'priority': priority,
};

Map<String, dynamic> breakdownJson({List<Map<String, dynamic>>? items}) => {
  'member': {
    'user_id': 'ivan',
    'display_name': 'Iván Ríos',
    'avatar': 'peach',
    'is_active': true,
  },
  'kind': 'planned',
  'range': {'start': '2026-03-16', 'end': '2026-03-22'},
  'items':
      items ??
      [
        breakdownItemJson(id: 'a', title: 'Regar las plantas', minutes: 10),
        breakdownItemJson(
          id: 'b',
          title: 'Planificar el menú',
          minutes: 40,
          effort: 1,
          mentalLoad: 5,
        ),
        breakdownItemJson(
          id: 'c',
          title: 'Limpiar el baño',
          date: '2026-03-21',
          minutes: 35,
          effort: 4,
          mentalLoad: 2,
        ),
      ],
};

HttpResponder respond({
  Map<String, dynamic>? load,
  Map<String, dynamic>? breakdown,
  List<Uri>? log,
}) => (request) async {
  if (request.uri.path.contains('/load/members/')) {
    log?.add(request.uri);
    return jsonResponse(breakdown ?? breakdownJson());
  }
  return jsonResponse(load ?? loadJson());
};

void main() {
  testWidgets('D3 explains the index of a member with real factors', (
    tester,
  ) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadBreakdownScreen(userId: 'ivan'),
      respond(log: log),
    );

    expect(
      tester.widget<AppTabBar>(find.byType(AppTabBar)).current,
      AppTab.load,
    );
    expect(log.single.path, endsWith('/load/members/ivan'));
    expect(log.single.queryParameters['kind'], 'planned');
    expect(find.text(LoadStrings.howItWorks), findsNWidgets(2));
    expect(find.text('Índice de Iván Ríos · 16 – 22 de marzo'), findsOneWidget);
    expect(find.text('Por encima'), findsOneWidget);
    expect(find.text('En rango ±5'), findsOneWidget);
    expect(
      find.text(
        'Iván Ríos lleva 38 % de la carga con 24 % de capacidad esperada: '
        '14 puntos por encima.',
      ),
      findsOneWidget,
    );
    expect(find.text(LoadStrings.formula), findsOneWidget);
    expect(find.text(LoadStrings.durationFactor), findsOneWidget);
    expect(find.text('5 h 10 de 10 h 20'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
    expect(find.text('media 2,7 de 5'), findsOneWidget);
    expect(find.text('media 3,3 de 5'), findsOneWidget);
  });

  testWidgets('D3 ranks the heaviest tasks by their load points', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const LoadBreakdownScreen(userId: 'ivan'),
      respond(),
    );

    await tester.scrollUntilVisible(find.text('Regar las plantas'), 200);
    final titles = [
      'Planificar el menú',
      'Limpiar el baño',
      'Regar las plantas',
    ];
    final tops = [
      for (final title in titles) tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('120 pts'), findsOneWidget);
    expect(find.text('105 pts'), findsOneWidget);
    expect(find.text('mié 18 · carga mental 5'), findsOneWidget);
    expect(find.text('sáb 21 · esfuerzo 4'), findsOneWidget);
  });

  testWidgets('D3 explains the formula from the info button', (tester) async {
    await pumpN2Screen(
      tester,
      const LoadBreakdownScreen(userId: 'ivan'),
      respond(),
    );

    await tester.tap(find.bySemanticsLabel(LoadStrings.formulaTooltip));
    await settle(tester);
    expect(find.text(LoadStrings.formulaTitle), findsOneWidget);
    expect(find.text(LoadStrings.formulaPriority), findsOneWidget);
  });

  testWidgets('D3 still explains the index without a capacity model', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const LoadBreakdownScreen(userId: 'ivan'),
      respond(
        load: loadJson(
          capacityStatus: 'not_configured',
          threshold: null,
          members: [
            memberLoadJson(id: 'ivan', name: 'Iván Ríos', capacity: null),
          ],
        ),
      ),
    );

    expect(find.text(LoadStrings.noCapacityModel), findsOneWidget);
    expect(find.text('Por encima'), findsNothing);
  });

  testWidgets('D1 opens the breakdown of a member', (tester) async {
    final screen = await pumpN2Screen(tester, const LoadScreen(), respond());

    await tester.scrollUntilVisible(find.text('Iván Ríos'), 200);
    await tapText(tester, 'Iván Ríos');
    expect(screen.location, '/load/members/ivan');
  });
}
