import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hogar_app/core/router/app_router.dart';
import 'package:hogar_app/core/router/route_names.dart';
import 'package:hogar_app/core/session/session_controller.dart';
import 'package:hogar_app/core/theme/app_theme.dart';
import 'package:hogar_app/core/widgets/app_tab_bar.dart';
import 'package:hogar_app/core/widgets/tab_layout.dart';
import 'package:hogar_app/features/households/presentation/screens/household_settings_screen.dart';

import '../support/fake_http_adapter.dart';
import '../support/n2_harness.dart';
import '../support/n2_screen_harness.dart';

Future<GoRouter> pumpTabs(WidgetTester tester, N2Harness harness) async {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      for (final tab in AppTab.values)
        GoRoute(
          name: tab.routeName,
          path: '/${tab.routeName}',
          builder: (context, state) => TabLayout(
            tab: tab,
            title: tab.label,
            alerts: const {AppTab.load},
            child: Text('body ${tab.name}'),
          ),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: harness.container,
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await settle(tester);
  return router;
}

void main() {
  testWidgets('the tab bar switches between the four main sections', (
    tester,
  ) async {
    final harness = N2Harness((request) async => jsonResponse({}));
    addTearDown(harness.dispose);
    await tester.runAsync(harness.signIn);
    final router = await pumpTabs(tester, harness);

    expect(find.text('body home'), findsOneWidget);
    expect(find.bySemanticsLabel('Mi perfil'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Carga'));
    await settle(tester);
    expect(find.text('body load'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/load',
    );
    await tester.tap(find.bySemanticsLabel('Hogar'));
    await settle(tester);
    expect(find.text('body household'), findsOneWidget);
  });

  testWidgets('signed out visitors cannot open the main sections', (
    tester,
  ) async {
    final harness = N2Harness((request) async => jsonResponse({}));
    addTearDown(harness.dispose);
    await tester.runAsync(
      () =>
          harness.container.read(sessionControllerProvider.notifier).restore(),
    );
    final router = harness.container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    router.goNamed(RouteNames.load);
    await settle(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
  });

  testWidgets('the household tab opens the household settings', (tester) async {
    final harness = N2Harness((request) async => jsonResponse({}));
    addTearDown(harness.dispose);
    await tester.runAsync(harness.signIn);
    final router = harness.container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    router.goNamed(RouteNames.home);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Hogar'));
    await settle(tester);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/households/settings',
    );
    expect(find.byType(HouseholdSettingsScreen), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
  });
}
