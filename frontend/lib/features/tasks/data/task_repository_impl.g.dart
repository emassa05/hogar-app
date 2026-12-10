part of 'task_repository_impl.dart';

String _$taskRepositoryHash() => r'a82ee8d7667a5b8a03bbbd105483d45135b28b5c';

@ProviderFor(taskRepository)
final taskRepositoryProvider = Provider<TaskRepository>.internal(
  taskRepository,
  name: r'taskRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$taskRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef TaskRepositoryRef = ProviderRef<TaskRepository>;
