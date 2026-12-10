part of 'dashboard_providers.dart';

String _$dashboardHash() => r'bd7bbbe76192830f732430a2c86e5b6cee611c41';

@ProviderFor(dashboard)
final dashboardProvider = AutoDisposeFutureProvider<Dashboard?>.internal(
  dashboard,
  name: r'dashboardProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef DashboardRef = AutoDisposeFutureProviderRef<Dashboard?>;
