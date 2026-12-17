part of 'swap_repository.dart';

String _$swapRepositoryHash() => r'cd06c3714547cf74f73229d69c19d43fac8690d3';

@ProviderFor(swapRepository)
final swapRepositoryProvider = Provider<SwapRepository>.internal(
  swapRepository,
  name: r'swapRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$swapRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef SwapRepositoryRef = ProviderRef<SwapRepository>;
