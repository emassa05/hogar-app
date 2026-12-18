part of 'task_controllers.dart';

String _$taskListHash() => r'd8db3cfd248919f5ad49dd57c4793e7039aec862';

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

@ProviderFor(taskList)
const taskListProvider = TaskListFamily();

class TaskListFamily extends Family<AsyncValue<TaskListData>> {
  const TaskListFamily();

  TaskListProvider call(String householdId) {
    return TaskListProvider(householdId);
  }

  @override
  TaskListProvider getProviderOverride(covariant TaskListProvider provider) {
    return call(provider.householdId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskListProvider';
}

class TaskListProvider extends AutoDisposeFutureProvider<TaskListData> {
  TaskListProvider(String householdId)
    : this._internal(
        (ref) => taskList(ref as TaskListRef, householdId),
        from: taskListProvider,
        name: r'taskListProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskListHash,
        dependencies: TaskListFamily._dependencies,
        allTransitiveDependencies: TaskListFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  TaskListProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
  }) : super.internal();

  final String householdId;

  @override
  Override overrideWith(
    FutureOr<TaskListData> Function(TaskListRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TaskListProvider._internal(
        (ref) => create(ref as TaskListRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<TaskListData> createElement() {
    return _TaskListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskListProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin TaskListRef on AutoDisposeFutureProviderRef<TaskListData> {
  String get householdId;
}

class _TaskListProviderElement
    extends AutoDisposeFutureProviderElement<TaskListData>
    with TaskListRef {
  _TaskListProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskListProvider).householdId;
}

String _$taskDetailHash() => r'fafa0a297785cbc3339455acab17db584f0922a5';

@ProviderFor(taskDetail)
const taskDetailProvider = TaskDetailFamily();

class TaskDetailFamily extends Family<AsyncValue<HouseholdTask>> {
  const TaskDetailFamily();

  TaskDetailProvider call(String householdId, String taskId) {
    return TaskDetailProvider(householdId, taskId);
  }

  @override
  TaskDetailProvider getProviderOverride(
    covariant TaskDetailProvider provider,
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
  String? get name => r'taskDetailProvider';
}

class TaskDetailProvider extends AutoDisposeFutureProvider<HouseholdTask> {
  TaskDetailProvider(String householdId, String taskId)
    : this._internal(
        (ref) => taskDetail(ref as TaskDetailRef, householdId, taskId),
        from: taskDetailProvider,
        name: r'taskDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskDetailHash,
        dependencies: TaskDetailFamily._dependencies,
        allTransitiveDependencies: TaskDetailFamily._allTransitiveDependencies,
        householdId: householdId,
        taskId: taskId,
      );

  TaskDetailProvider._internal(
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
  Override overrideWith(
    FutureOr<HouseholdTask> Function(TaskDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TaskDetailProvider._internal(
        (ref) => create(ref as TaskDetailRef),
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
  AutoDisposeFutureProviderElement<HouseholdTask> createElement() {
    return _TaskDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskDetailProvider &&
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
mixin TaskDetailRef on AutoDisposeFutureProviderRef<HouseholdTask> {
  String get householdId;

  String get taskId;
}

class _TaskDetailProviderElement
    extends AutoDisposeFutureProviderElement<HouseholdTask>
    with TaskDetailRef {
  _TaskDetailProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskDetailProvider).householdId;
  @override
  String get taskId => (origin as TaskDetailProvider).taskId;
}

String _$taskHouseholdHash() => r'0800ec3e70006f7c8dfba6600ba70b1d3ae47cd7';

@ProviderFor(taskHousehold)
const taskHouseholdProvider = TaskHouseholdFamily();

class TaskHouseholdFamily extends Family<AsyncValue<HouseholdDetail>> {
  const TaskHouseholdFamily();

  TaskHouseholdProvider call(String householdId) {
    return TaskHouseholdProvider(householdId);
  }

  @override
  TaskHouseholdProvider getProviderOverride(
    covariant TaskHouseholdProvider provider,
  ) {
    return call(provider.householdId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskHouseholdProvider';
}

class TaskHouseholdProvider extends AutoDisposeFutureProvider<HouseholdDetail> {
  TaskHouseholdProvider(String householdId)
    : this._internal(
        (ref) => taskHousehold(ref as TaskHouseholdRef, householdId),
        from: taskHouseholdProvider,
        name: r'taskHouseholdProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskHouseholdHash,
        dependencies: TaskHouseholdFamily._dependencies,
        allTransitiveDependencies:
            TaskHouseholdFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  TaskHouseholdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
  }) : super.internal();

  final String householdId;

  @override
  Override overrideWith(
    FutureOr<HouseholdDetail> Function(TaskHouseholdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TaskHouseholdProvider._internal(
        (ref) => create(ref as TaskHouseholdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<HouseholdDetail> createElement() {
    return _TaskHouseholdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskHouseholdProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin TaskHouseholdRef on AutoDisposeFutureProviderRef<HouseholdDetail> {
  String get householdId;
}

class _TaskHouseholdProviderElement
    extends AutoDisposeFutureProviderElement<HouseholdDetail>
    with TaskHouseholdRef {
  _TaskHouseholdProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskHouseholdProvider).householdId;
}

String _$taskListFiltersControllerHash() =>
    r'f4e69bef0d3be4548c2fd7bfee17c16288cf65ba';

abstract class _$TaskListFiltersController
    extends BuildlessAutoDisposeNotifier<TaskListFilters> {
  late final String householdId;

  TaskListFilters build(String householdId);
}

@ProviderFor(TaskListFiltersController)
const taskListFiltersControllerProvider = TaskListFiltersControllerFamily();

class TaskListFiltersControllerFamily extends Family<TaskListFilters> {
  const TaskListFiltersControllerFamily();

  TaskListFiltersControllerProvider call(String householdId) {
    return TaskListFiltersControllerProvider(householdId);
  }

  @override
  TaskListFiltersControllerProvider getProviderOverride(
    covariant TaskListFiltersControllerProvider provider,
  ) {
    return call(provider.householdId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskListFiltersControllerProvider';
}

class TaskListFiltersControllerProvider
    extends
        AutoDisposeNotifierProviderImpl<
          TaskListFiltersController,
          TaskListFilters
        > {
  TaskListFiltersControllerProvider(String householdId)
    : this._internal(
        () => TaskListFiltersController()..householdId = householdId,
        from: taskListFiltersControllerProvider,
        name: r'taskListFiltersControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskListFiltersControllerHash,
        dependencies: TaskListFiltersControllerFamily._dependencies,
        allTransitiveDependencies:
            TaskListFiltersControllerFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  TaskListFiltersControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
  }) : super.internal();

  final String householdId;

  @override
  TaskListFilters runNotifierBuild(
    covariant TaskListFiltersController notifier,
  ) {
    return notifier.build(householdId);
  }

  @override
  Override overrideWith(TaskListFiltersController Function() create) {
    return ProviderOverride(
      origin: this,
      override: TaskListFiltersControllerProvider._internal(
        () => create()..householdId = householdId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<TaskListFiltersController, TaskListFilters>
  createElement() {
    return _TaskListFiltersControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskListFiltersControllerProvider &&
        other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin TaskListFiltersControllerRef
    on AutoDisposeNotifierProviderRef<TaskListFilters> {
  String get householdId;
}

class _TaskListFiltersControllerProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          TaskListFiltersController,
          TaskListFilters
        >
    with TaskListFiltersControllerRef {
  _TaskListFiltersControllerProviderElement(super.provider);

  @override
  String get householdId =>
      (origin as TaskListFiltersControllerProvider).householdId;
}

String _$taskEventHistoryHash() => r'db65827ece33d640043a2363c02b415c82978d2a';

abstract class _$TaskEventHistory
    extends BuildlessAutoDisposeAsyncNotifier<TaskEventFeed> {
  late final String householdId;
  late final String taskId;

  FutureOr<TaskEventFeed> build(String householdId, String taskId);
}

@ProviderFor(TaskEventHistory)
const taskEventHistoryProvider = TaskEventHistoryFamily();

class TaskEventHistoryFamily extends Family<AsyncValue<TaskEventFeed>> {
  const TaskEventHistoryFamily();

  TaskEventHistoryProvider call(String householdId, String taskId) {
    return TaskEventHistoryProvider(householdId, taskId);
  }

  @override
  TaskEventHistoryProvider getProviderOverride(
    covariant TaskEventHistoryProvider provider,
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
  String? get name => r'taskEventHistoryProvider';
}

class TaskEventHistoryProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<TaskEventHistory, TaskEventFeed> {
  TaskEventHistoryProvider(String householdId, String taskId)
    : this._internal(
        () => TaskEventHistory()
          ..householdId = householdId
          ..taskId = taskId,
        from: taskEventHistoryProvider,
        name: r'taskEventHistoryProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskEventHistoryHash,
        dependencies: TaskEventHistoryFamily._dependencies,
        allTransitiveDependencies:
            TaskEventHistoryFamily._allTransitiveDependencies,
        householdId: householdId,
        taskId: taskId,
      );

  TaskEventHistoryProvider._internal(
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
  FutureOr<TaskEventFeed> runNotifierBuild(
    covariant TaskEventHistory notifier,
  ) {
    return notifier.build(householdId, taskId);
  }

  @override
  Override overrideWith(TaskEventHistory Function() create) {
    return ProviderOverride(
      origin: this,
      override: TaskEventHistoryProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<TaskEventHistory, TaskEventFeed>
  createElement() {
    return _TaskEventHistoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskEventHistoryProvider &&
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
mixin TaskEventHistoryRef
    on AutoDisposeAsyncNotifierProviderRef<TaskEventFeed> {
  String get householdId;

  String get taskId;
}

class _TaskEventHistoryProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<TaskEventHistory, TaskEventFeed>
    with TaskEventHistoryRef {
  _TaskEventHistoryProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskEventHistoryProvider).householdId;
  @override
  String get taskId => (origin as TaskEventHistoryProvider).taskId;
}

String _$taskActionsHash() => r'96be2bb3ed98d4d15b8bb277061c5123ceb2e2fe';

abstract class _$TaskActions
    extends BuildlessAutoDisposeNotifier<TaskActionState> {
  late final String householdId;

  TaskActionState build(String householdId);
}

@ProviderFor(TaskActions)
const taskActionsProvider = TaskActionsFamily();

class TaskActionsFamily extends Family<TaskActionState> {
  const TaskActionsFamily();

  TaskActionsProvider call(String householdId) {
    return TaskActionsProvider(householdId);
  }

  @override
  TaskActionsProvider getProviderOverride(
    covariant TaskActionsProvider provider,
  ) {
    return call(provider.householdId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskActionsProvider';
}

class TaskActionsProvider
    extends AutoDisposeNotifierProviderImpl<TaskActions, TaskActionState> {
  TaskActionsProvider(String householdId)
    : this._internal(
        () => TaskActions()..householdId = householdId,
        from: taskActionsProvider,
        name: r'taskActionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskActionsHash,
        dependencies: TaskActionsFamily._dependencies,
        allTransitiveDependencies: TaskActionsFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  TaskActionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
  }) : super.internal();

  final String householdId;

  @override
  TaskActionState runNotifierBuild(covariant TaskActions notifier) {
    return notifier.build(householdId);
  }

  @override
  Override overrideWith(TaskActions Function() create) {
    return ProviderOverride(
      origin: this,
      override: TaskActionsProvider._internal(
        () => create()..householdId = householdId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<TaskActions, TaskActionState>
  createElement() {
    return _TaskActionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskActionsProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin TaskActionsRef on AutoDisposeNotifierProviderRef<TaskActionState> {
  String get householdId;
}

class _TaskActionsProviderElement
    extends AutoDisposeNotifierProviderElement<TaskActions, TaskActionState>
    with TaskActionsRef {
  _TaskActionsProviderElement(super.provider);

  @override
  String get householdId => (origin as TaskActionsProvider).householdId;
}
