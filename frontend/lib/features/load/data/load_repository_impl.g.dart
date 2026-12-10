part of 'load_repository_impl.dart';

String _$loadRepositoryHash() => r'a17a1625c0f7e0ff796ba6293d838a6c1555ee56';

@ProviderFor(loadRepository)
final loadRepositoryProvider = Provider<LoadRepository>.internal(
  loadRepository,
  name: r'loadRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$loadRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef LoadRepositoryRef = ProviderRef<LoadRepository>;
