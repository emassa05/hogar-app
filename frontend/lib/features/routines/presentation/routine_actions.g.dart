part of 'routine_actions.dart';

String _$routineActionsHash() => r'16cf4627298f59e36b9f0f75d585b7c880ea7ed5';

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

abstract class _$RoutineActions
    extends BuildlessAutoDisposeNotifier<TaskActionState> {
  late final String householdId;

  TaskActionState build(String householdId);
}

@ProviderFor(RoutineActions)
const routineActionsProvider = RoutineActionsFamily();

class RoutineActionsFamily extends Family<TaskActionState> {
  const RoutineActionsFamily();

  RoutineActionsProvider call(String householdId) {
    return RoutineActionsProvider(householdId);
  }

  @override
  RoutineActionsProvider getProviderOverride(
    covariant RoutineActionsProvider provider,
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
  String? get name => r'routineActionsProvider';
}

class RoutineActionsProvider
    extends AutoDisposeNotifierProviderImpl<RoutineActions, TaskActionState> {
  RoutineActionsProvider(String householdId)
    : this._internal(
        () => RoutineActions()..householdId = householdId,
        from: routineActionsProvider,
        name: r'routineActionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$routineActionsHash,
        dependencies: RoutineActionsFamily._dependencies,
        allTransitiveDependencies:
            RoutineActionsFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  RoutineActionsProvider._internal(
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
  TaskActionState runNotifierBuild(covariant RoutineActions notifier) {
    return notifier.build(householdId);
  }

  @override
  Override overrideWith(RoutineActions Function() create) {
    return ProviderOverride(
      origin: this,
      override: RoutineActionsProvider._internal(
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
  AutoDisposeNotifierProviderElement<RoutineActions, TaskActionState>
  createElement() {
    return _RoutineActionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineActionsProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin RoutineActionsRef on AutoDisposeNotifierProviderRef<TaskActionState> {
  String get householdId;
}

class _RoutineActionsProviderElement
    extends AutoDisposeNotifierProviderElement<RoutineActions, TaskActionState>
    with RoutineActionsRef {
  _RoutineActionsProviderElement(super.provider);

  @override
  String get householdId => (origin as RoutineActionsProvider).householdId;
}
