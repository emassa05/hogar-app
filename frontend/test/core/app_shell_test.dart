import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hogar_app/core/router/app_router.dart';
import 'package:hogar_app/core/router/route_names.dart';
import 'package:hogar_app/core/session/session_controller.dart';
import 'package:hogar_app/core/theme/app_theme.dart';
import 'package:hogar_app/core/theme/app_typography.dart';
import 'package:hogar_app/core/widgets/app_tab_bar.dart';
import 'package:hogar_app/core/widgets/tab_layout.dart';
import 'package:hogar_app/features/households/presentation/screens/household_settings_screen.dart';
import 'package:hogar_app/features/profile/presentation/screens/member_profile_screen.dart';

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

  testWidgets('the header photo opens the profile and back returns', (
    tester,
  ) async {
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
    router.goNamed(RouteNames.load);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Mi perfil'));
    await settle(tester);
    final profile = tester.widget<MemberProfileScreen>(
      find.byType(MemberProfileScreen),
    );
    expect(profile.householdId, 'household-1');
    expect(profile.userId, 'me');

    await tester.tap(find.bySemanticsLabel('Volver'));
    await settle(tester);
    expect(find.byType(MemberProfileScreen), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/load');
  });

  testWidgets('the household tab uses the same title as the other tabs', (
    tester,
  ) async {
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
    router.goNamed(RouteNames.householdSettings);
    await settle(tester);
    final title = find.descendant(
      of: find.byType(TabLayout),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data == 'Hogar' &&
            widget.style == AppTypography.screenTitle,
      ),
    );
    expect(title, findsOneWidget);
  });

  testWidgets('only the main sections fade when they open', (tester) async {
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
    Object settingsOf(Type screen) =>
        ModalRoute.of(tester.element(find.byType(screen)))!.settings;

    for (final tab in AppTab.values) {
      router.goNamed(tab.routeName);
      await settle(tester);
      expect(settingsOf(AppTabBar), isA<CustomTransitionPage<void>>());
    }
    await tester.tap(find.bySemanticsLabel('Mi perfil'));
    await settle(tester);
    expect(
      settingsOf(MemberProfileScreen),
      isNot(isA<CustomTransitionPage<void>>()),
    );
  });
}
