part of 'swap_controllers.dart';

String _$swapDetailHash() => r'f80360e4182e20bc7015781a2645a0ae087636dc';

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

@ProviderFor(swapDetail)
const swapDetailProvider = SwapDetailFamily();

class SwapDetailFamily extends Family<AsyncValue<SwapRequest>> {
  const SwapDetailFamily();

  SwapDetailProvider call(String householdId, String swapId) {
    return SwapDetailProvider(householdId, swapId);
  }

  @override
  SwapDetailProvider getProviderOverride(
    covariant SwapDetailProvider provider,
  ) {
    return call(provider.householdId, provider.swapId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'swapDetailProvider';
}

class SwapDetailProvider extends AutoDisposeFutureProvider<SwapRequest> {
  SwapDetailProvider(String householdId, String swapId)
    : this._internal(
        (ref) => swapDetail(ref as SwapDetailRef, householdId, swapId),
        from: swapDetailProvider,
        name: r'swapDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$swapDetailHash,
        dependencies: SwapDetailFamily._dependencies,
        allTransitiveDependencies: SwapDetailFamily._allTransitiveDependencies,
        householdId: householdId,
        swapId: swapId,
      );

  SwapDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.householdId,
    required this.swapId,
  }) : super.internal();

  final String householdId;
  final String swapId;

  @override
  Override overrideWith(
    FutureOr<SwapRequest> Function(SwapDetailRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SwapDetailProvider._internal(
        (ref) => create(ref as SwapDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        householdId: householdId,
        swapId: swapId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<SwapRequest> createElement() {
    return _SwapDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SwapDetailProvider &&
        other.householdId == householdId &&
        other.swapId == swapId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);
    hash = _SystemHash.combine(hash, swapId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin SwapDetailRef on AutoDisposeFutureProviderRef<SwapRequest> {
  String get householdId;

  String get swapId;
}

class _SwapDetailProviderElement
    extends AutoDisposeFutureProviderElement<SwapRequest>
    with SwapDetailRef {
  _SwapDetailProviderElement(super.provider);

  @override
  String get householdId => (origin as SwapDetailProvider).householdId;
  @override
  String get swapId => (origin as SwapDetailProvider).swapId;
}

String _$incomingSwapsHash() => r'd01440290c053706c026fc6c2a7ef69337262ea5';

@ProviderFor(incomingSwaps)
const incomingSwapsProvider = IncomingSwapsFamily();

class IncomingSwapsFamily extends Family<AsyncValue<List<SwapRequest>>> {
  const IncomingSwapsFamily();

  IncomingSwapsProvider call(String householdId) {
    return IncomingSwapsProvider(householdId);
  }

  @override
  IncomingSwapsProvider getProviderOverride(
    covariant IncomingSwapsProvider provider,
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
  String? get name => r'incomingSwapsProvider';
}

class IncomingSwapsProvider
    extends AutoDisposeFutureProvider<List<SwapRequest>> {
  IncomingSwapsProvider(String householdId)
    : this._internal(
        (ref) => incomingSwaps(ref as IncomingSwapsRef, householdId),
        from: incomingSwapsProvider,
        name: r'incomingSwapsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$incomingSwapsHash,
        dependencies: IncomingSwapsFamily._dependencies,
        allTransitiveDependencies:
            IncomingSwapsFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  IncomingSwapsProvider._internal(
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
    FutureOr<List<SwapRequest>> Function(IncomingSwapsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: IncomingSwapsProvider._internal(
        (ref) => create(ref as IncomingSwapsRef),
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
  AutoDisposeFutureProviderElement<List<SwapRequest>> createElement() {
    return _IncomingSwapsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IncomingSwapsProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin IncomingSwapsRef on AutoDisposeFutureProviderRef<List<SwapRequest>> {
  String get householdId;
}

class _IncomingSwapsProviderElement
    extends AutoDisposeFutureProviderElement<List<SwapRequest>>
    with IncomingSwapsRef {
  _IncomingSwapsProviderElement(super.provider);

  @override
  String get householdId => (origin as IncomingSwapsProvider).householdId;
}

String _$swapCandidatesHash() => r'791f5e00b99930571f77c9b7f4838c4a96678dd5';

@ProviderFor(swapCandidates)
const swapCandidatesProvider = SwapCandidatesFamily();

class SwapCandidatesFamily extends Family<AsyncValue<List<HouseholdTask>>> {
  const SwapCandidatesFamily();

  SwapCandidatesProvider call(String householdId) {
    return SwapCandidatesProvider(householdId);
  }

  @override
  SwapCandidatesProvider getProviderOverride(
    covariant SwapCandidatesProvider provider,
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
  String? get name => r'swapCandidatesProvider';
}

class SwapCandidatesProvider
    extends AutoDisposeFutureProvider<List<HouseholdTask>> {
  SwapCandidatesProvider(String householdId)
    : this._internal(
        (ref) => swapCandidates(ref as SwapCandidatesRef, householdId),
        from: swapCandidatesProvider,
        name: r'swapCandidatesProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$swapCandidatesHash,
        dependencies: SwapCandidatesFamily._dependencies,
        allTransitiveDependencies:
            SwapCandidatesFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  SwapCandidatesProvider._internal(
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
    FutureOr<List<HouseholdTask>> Function(SwapCandidatesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SwapCandidatesProvider._internal(
        (ref) => create(ref as SwapCandidatesRef),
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
  AutoDisposeFutureProviderElement<List<HouseholdTask>> createElement() {
    return _SwapCandidatesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SwapCandidatesProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin SwapCandidatesRef on AutoDisposeFutureProviderRef<List<HouseholdTask>> {
  String get householdId;
}

class _SwapCandidatesProviderElement
    extends AutoDisposeFutureProviderElement<List<HouseholdTask>>
    with SwapCandidatesRef {
  _SwapCandidatesProviderElement(super.provider);

  @override
  String get householdId => (origin as SwapCandidatesProvider).householdId;
}

String _$swapActionsHash() => r'3f0a21085942595667c2c7dc9f8d5153eea33bb7';

abstract class _$SwapActions
    extends BuildlessAutoDisposeNotifier<TaskActionState> {
  late final String householdId;

  TaskActionState build(String householdId);
}

@ProviderFor(SwapActions)
const swapActionsProvider = SwapActionsFamily();

class SwapActionsFamily extends Family<TaskActionState> {
  const SwapActionsFamily();

  SwapActionsProvider call(String householdId) {
    return SwapActionsProvider(householdId);
  }

  @override
  SwapActionsProvider getProviderOverride(
    covariant SwapActionsProvider provider,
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
  String? get name => r'swapActionsProvider';
}

class SwapActionsProvider
    extends AutoDisposeNotifierProviderImpl<SwapActions, TaskActionState> {
  SwapActionsProvider(String householdId)
    : this._internal(
        () => SwapActions()..householdId = householdId,
        from: swapActionsProvider,
        name: r'swapActionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$swapActionsHash,
        dependencies: SwapActionsFamily._dependencies,
        allTransitiveDependencies: SwapActionsFamily._allTransitiveDependencies,
        householdId: householdId,
      );

  SwapActionsProvider._internal(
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
  TaskActionState runNotifierBuild(covariant SwapActions notifier) {
    return notifier.build(householdId);
  }

  @override
  Override overrideWith(SwapActions Function() create) {
    return ProviderOverride(
      origin: this,
      override: SwapActionsProvider._internal(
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
  AutoDisposeNotifierProviderElement<SwapActions, TaskActionState>
  createElement() {
    return _SwapActionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SwapActionsProvider && other.householdId == householdId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, householdId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin SwapActionsRef on AutoDisposeNotifierProviderRef<TaskActionState> {
  String get householdId;
}

class _SwapActionsProviderElement
    extends AutoDisposeNotifierProviderElement<SwapActions, TaskActionState>
    with SwapActionsRef {
  _SwapActionsProviderElement(super.provider);

  @override
  String get householdId => (origin as SwapActionsProvider).householdId;
}
