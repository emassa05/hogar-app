part of 'routine_repository.dart';

String _$routineRepositoryHash() => r'1abdf17c99dcb68f6e3f60bd297e2104a0d48363';

@ProviderFor(routineRepository)
final routineRepositoryProvider = Provider<RoutineRepository>.internal(
  routineRepository,
  name: r'routineRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$routineRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef RoutineRepositoryRef = ProviderRef<RoutineRepository>;
