import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/load/presentation/load_strings.dart';
import 'package:hogar_app/features/load/presentation/screens/load_screen.dart';
import 'package:hogar_app/features/load/presentation/widgets/distribution_card.dart';
import 'package:hogar_app/features/suggestions/presentation/screens/suggestion_detail_screen.dart';
import 'package:hogar_app/features/suggestions/presentation/screens/suggestions_screen.dart';
import '../load/load_fixtures.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import 'suggestion_fixtures.dart';

void main() {
  final pending = suggestionPageJson([
    suggestionJson(),
    suggestionJson(
      id: 'suggestion-2',
      status: 'pending_approval',
      title: 'Cocinar la cena',
      to: personJson('pablo', 'Pablo Soto', 'green'),
      decision: 'accepted',
    ),
  ]);

  testWidgets('E1 explains each open suggestion', (tester) async {
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(page: pending),
    );
    expect(find.text('2 cambios propuestos'), findsOneWidget);
    expect(
      find.text('Detectado: Iván supera su capacidad en 14 puntos esta semana'),
      findsOneWidget,
    );
    expect(find.text('Pasar «Limpiar el baño» a Lu'), findsOneWidget);
    expect(find.text('Iván → Lu · sáb 21 mar'), findsOneWidget);
    expect(
      find.text('Iván está 14 puntos sobre su capacidad esta semana.'),
      findsWidgets,
    );
    expect(find.text('Aceptar'), findsOneWidget);
    expect(find.text('Rechazar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Aprobar'), 200);
    expect(find.text('Descartar'), findsNWidgets(2));
  });

  testWidgets('E1 lets an involved member decline', (tester) async {
    final posts = <RequestOptions>[];
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: suggestionPageJson([suggestionJson()]),
        role: 'member',
        posts: posts,
        onPost: (_) => suggestionJson(status: 'rejected', decision: 'declined'),
      ),
    );
    expect(find.text('Descartar'), findsNothing);
    await tapText(tester, 'Rechazar');
    expect(posts.single.uri.path, endsWith('/suggestion-1/agreement'));
    expect(bodyOf(posts.single), {'decision': 'decline'});
    expect(find.text('Pasar «Limpiar el baño» a Lu'), findsNothing);
  });

  testWidgets('E1 lets an admin approve with an idempotency key', (
    tester,
  ) async {
    final posts = <RequestOptions>[];
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: pending,
        posts: posts,
        onPost: (_) => suggestionJson(id: 'suggestion-2', status: 'approved'),
      ),
    );
    await tapText(tester, 'Aprobar');
    expect(posts.single.uri.path, endsWith('/suggestion-2/approval'));
    expect(posts.single.headers['Idempotency-Key'], isNotEmpty);
    expect(find.text('Pasar «Cocinar la cena» a Pablo'), findsNothing);
    expect(find.text('1 cambio propuesto'), findsOneWidget);
  });

  testWidgets('E1 tells others who still has to answer', (tester) async {
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: suggestionPageJson([
          suggestionJson(to: personJson('pablo', 'Pablo Soto', 'green')),
        ]),
        role: 'member',
      ),
    );
    expect(find.text('Esperando a Pablo'), findsOneWidget);
    expect(find.text('Aceptar'), findsNothing);
  });

  testWidgets('E1 keeps the suggestion when the answer fails', (tester) async {
    await pumpN2Screen(tester, const SuggestionsScreen(), (request) async {
      if (request.method == 'POST') {
        return apiError('SUGGESTION_NOT_PENDING', 409);
      }
      return suggestionResponder(page: suggestionPageJson([suggestionJson()]))(
        request,
      );
    });
    await tapText(tester, 'Aceptar');
    expect(find.text('Esta sugerencia ya fue resuelta.'), findsOneWidget);
    expect(find.text('Pasar «Limpiar el baño» a Lu'), findsOneWidget);
  });

  testWidgets('E3 shows a balanced household', (tester) async {
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: suggestionPageJson([]),
        load: loadJson(
          members: [
            memberLoadJson(
              id: 'a',
              name: 'Ana',
              share: 33,
              deviation: 3,
              imbalanced: false,
            ),
          ],
        ),
      ),
    );
    expect(find.text('El reparto está equilibrado'), findsOneWidget);
    expect(
      find.textContaining('Nadie se desvía más de 5 puntos'),
      findsOneWidget,
    );
    expect(find.text('Desequilibrio actual: 3 puntos'), findsOneWidget);
  });

  testWidgets('E3 does not call an imbalanced household balanced', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(page: suggestionPageJson([])),
    );
    expect(find.text('El reparto está equilibrado'), findsNothing);
    expect(find.text('Por ahora no hay cambios que proponer'), findsOneWidget);
    expect(find.text('Desequilibrio actual: 14 puntos'), findsOneWidget);
  });

  testWidgets('E1 shows the next suggestion after declining one', (
    tester,
  ) async {
    final page = suggestionPageJson([suggestionJson()]);
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: page,
        onPost: (_) {
          page['items'] = [
            suggestionJson(id: 'suggestion-2', title: 'Cocinar la cena'),
          ];
          return suggestionJson(status: 'rejected', decision: 'declined');
        },
      ),
    );
    await tapText(tester, 'Rechazar');
    expect(find.text('Pasar «Limpiar el baño» a Lu'), findsNothing);
    expect(find.text('Pasar «Cocinar la cena» a Lu'), findsOneWidget);
  });

  testWidgets('E3 explains why nothing is generated yet', (tester) async {
    await pumpN2Screen(
      tester,
      const SuggestionsScreen(),
      suggestionResponder(
        page: suggestionPageJson([], generation: 'capacity_not_configured'),
      ),
    );
    expect(find.text('Aún no hay sugerencias'), findsOneWidget);
    expect(
      find.text(
        'Las sugerencias aparecen cuando el hogar acuerda un reparto de capacidad.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('E2 details the factors and accepts', (tester) async {
    final posts = <RequestOptions>[];
    await pumpN2Screen(
      tester,
      const SuggestionDetailScreen(suggestionId: 'suggestion-1'),
      suggestionResponder(
        page: pending,
        posts: posts,
        onPost: (_) =>
            suggestionJson(status: 'pending_approval', decision: 'accepted'),
      ),
    );
    expect(find.text('Sugerencia 1 de 2'), findsOneWidget);
    expect(find.text('Factores considerados'), findsOneWidget);
    expect(find.text('Sobre su capacidad'), findsOneWidget);
    expect(find.text('Preferencias'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Aceptar'), 200);
    expect(find.text('Aceptó'), findsOneWidget);
    await tapText(tester, 'Aceptar');
    expect(bodyOf(posts.single), {'decision': 'accept'});
  });

  testWidgets('E2 reports a suggestion that is gone', (tester) async {
    await pumpN2Screen(
      tester,
      const SuggestionDetailScreen(suggestionId: 'missing'),
      suggestionResponder(page: pending),
    );
    expect(find.text('Esta sugerencia ya no está disponible.'), findsOneWidget);
  });

  testWidgets('load links to suggestions without pending changes', (
    tester,
  ) async {
    final screen = await pumpN2Screen(
      tester,
      const LoadScreen(),
      suggestionResponder(
        page: suggestionPageJson([]),
        load: loadJson(
          members: [memberLoadJson(id: 'user-1', name: 'Marta')],
        ),
      ),
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text(LoadStrings.seeHistory)).dy,
      tester.getCenter(find.text(LoadStrings.howItWorks)).dy,
    );
    expect(
      tester.getTopLeft(find.text('Sugerencias')).dy,
      greaterThan(tester.getBottomLeft(find.byType(DistributionCard)).dy),
    );
    await tapText(tester, 'Sugerencias');
    expect(screen.location, '/load/suggestions');
  });

  testWidgets('resolved suggestions appear separately from pending actions', (
    tester,
  ) async {
    final respond = suggestionResponder(page: suggestionPageJson([]));
    await pumpN2Screen(tester, const SuggestionsScreen(), (request) async {
      if (request.queryParameters['status'] ==
          'approved,rejected,dismissed,obsolete') {
        return jsonResponse(
          suggestionPageJson([suggestionJson(status: 'approved')]),
        );
      }
      return respond(request);
    });
    expect(find.text('Sugerencias anteriores'), findsOneWidget);
    expect(find.text('Aprobada'), findsOneWidget);
  });

  testWidgets('D1 opens the suggestions from the banner', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const LoadScreen(),
      suggestionResponder(page: pending),
    );
    await tapText(tester, '2 sugerencias para equilibrar');
    expect(screen.location, '/load/suggestions');
  });

  for (final (name, screen) in [
    ('E1', const SuggestionsScreen()),
    ('E2', const SuggestionDetailScreen(suggestionId: 'suggestion-1')),
  ]) {
    testWidgets('$name lays out at 200 percent text', (tester) async {
      await pumpN2Screen(
        tester,
        screen,
        suggestionResponder(page: pending),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
