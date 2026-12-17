part of 'comment_controller.dart';

String _$taskCommentsHash() => r'a264e55569bc523c8c5826ebaa5c9f7daff287c8';

class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    hash = 0x1fffffff & (hash + value);
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$TaskComments
    extends BuildlessAutoDisposeAsyncNotifier<List<TaskComment>> {
  late final String householdId;
  late final String taskId;

  FutureOr<List<TaskComment>> build(String householdId, String taskId);
}

@ProviderFor(TaskComments)
const taskCommentsProvider = TaskCommentsFamily();

class TaskCommentsFamily extends Family<AsyncValue<List<TaskComment>>> {
  const TaskCommentsFamily();

  TaskCommentsProvider call(String householdId, String taskId) {
    return TaskCommentsProvider(householdId, taskId);
  }

  @override
  TaskCommentsProvider getProviderOverride(
    covariant TaskCommentsProvider provider,
  ) {
    return call(provider.householdId, provider.taskId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskCommentsProvider';
}

class TaskCommentsProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<TaskComments, List<TaskComment>> {
  TaskCommentsProvider(String householdId, String taskId)
    : this._internal(
        () => TaskComments()
          ..householdId = householdId
          ..taskId = taskId,
        from: taskCommentsProvider,
        name: r'taskCommentsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskCommentsHash,
        dependencies: TaskCommentsFamily._dependencies,
        allTransitiveDependencies:
            TaskCommentsFamily._allTransitiveDependencies,
        householdId: householdId,
        taskId: taskId,
      );

  TaskCommentsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
    required this.taskId,
  }) : super.internal();

  final String householdId;
  final String taskId;

  @override
  FutureOr<List<TaskComment>> runNotifierBuild(
    covariant TaskComments notifier,
  ) {
    return notifier.build(householdId, taskId);
  }

  @override
  Override overrideWith(TaskComments Function() create) {
    return ProviderOverride(
      origin: this,
      override: TaskCommentsProvider._internal(
        () => create()
          ..householdId = householdId
          ..taskId = taskId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
        taskId: taskId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<TaskComments, List<TaskComment>>
  createElement() {
    return _TaskCommentsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskCommentsProvider &&
        other.householdId == householdId &&
        other.taskId == taskId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);
    hash = _SystemHash.combine(hash, taskId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin TaskCommentsRef
    on AutoDisposeAsyncNotifierProviderRef<List<TaskComment>> {
  String get householdId;

  String get taskId;
}

class _TaskCommentsProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<TaskComments, List<TaskComment>>
    with TaskCommentsRef {
  _TaskCommentsProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskCommentsProvider).householdId;
  @override
  String get taskId => (origin as TaskCommentsProvider).taskId;
}
