part of 'dashboard_repository_impl.dart';

String _$dashboardRepositoryHash() =>
    r'931ece9620f1666169b5ef926bf6c5fe227e7ae5';

@ProviderFor(dashboardRepository)
final dashboardRepositoryProvider = Provider<DashboardRepository>.internal(
  dashboardRepository,
  name: r'dashboardRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef DashboardRepositoryRef = ProviderRef<DashboardRepository>;
