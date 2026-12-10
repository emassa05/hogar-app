part of 'load_providers.dart';

String _$householdLoadHash() => r'0f002a872fe4e1cb7d0236d0b239c45a4ea06e35';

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

@ProviderFor(householdLoad)
const householdLoadProvider = HouseholdLoadFamily();

class HouseholdLoadFamily extends Family<AsyncValue<LoadDistribution?>> {
  const HouseholdLoadFamily();

  HouseholdLoadProvider call(LoadPeriod period, DateTime date) {
    return HouseholdLoadProvider(period, date);
  }

  @override
  HouseholdLoadProvider getProviderOverride(
    covariant HouseholdLoadProvider provider,
  ) {
    return call(provider.period, provider.date);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'householdLoadProvider';
}

class HouseholdLoadProvider
    extends AutoDisposeFutureProvider<LoadDistribution?> {
  HouseholdLoadProvider(LoadPeriod period, DateTime date)
    : this._internal(
        (ref) => householdLoad(ref as HouseholdLoadRef, period, date),
        from: householdLoadProvider,
        name: r'householdLoadProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$householdLoadHash,
        dependencies: HouseholdLoadFamily._dependencies,
        allTransitiveDependencies:
            HouseholdLoadFamily._allTransitiveDependencies,
        period: period,
        date: date,
      );

  HouseholdLoadProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.period,
    required this.date,
  }) : super.internal();

  final LoadPeriod period;
  final DateTime date;

  @override
  Override overrideWith(
    FutureOr<LoadDistribution?> Function(HouseholdLoadRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HouseholdLoadProvider._internal(
        (ref) => create(ref as HouseholdLoadRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        period: period,
        date: date,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<LoadDistribution?> createElement() {
    return _HouseholdLoadProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HouseholdLoadProvider &&
        other.period == period &&
        other.date == date;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, period.hashCode);
    hash = _SystemHash.combine(hash, date.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
mixin HouseholdLoadRef on AutoDisposeFutureProviderRef<LoadDistribution?> {
  LoadPeriod get period;

  DateTime get date;
}

class _HouseholdLoadProviderElement
    extends AutoDisposeFutureProviderElement<LoadDistribution?>
    with HouseholdLoadRef {
  _HouseholdLoadProviderElement(super.provider);

  @override
  LoadPeriod get period => (origin as HouseholdLoadProvider).period;
  @override
  DateTime get date => (origin as HouseholdLoadProvider).date;
}

String _$selectedLoadHash() => r'f5e64fbdf7694b03de5ada5ae6ed446b8fa19e3d';

@ProviderFor(selectedLoad)
final selectedLoadProvider =
    AutoDisposeFutureProvider<LoadDistribution?>.internal(
      selectedLoad,
      name: r'selectedLoadProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedLoadHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef SelectedLoadRef = AutoDisposeFutureProviderRef<LoadDistribution?>;
String _$currentWeekLoadHash() => r'0f99c6bbaf80b0d975bb997d6fa2618194fe82dc';

@ProviderFor(currentWeekLoad)
final currentWeekLoadProvider =
    AutoDisposeFutureProvider<LoadDistribution?>.internal(
      currentWeekLoad,
      name: r'currentWeekLoadProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$currentWeekLoadHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef CurrentWeekLoadRef = AutoDisposeFutureProviderRef<LoadDistribution?>;
String _$loadHistoryHash() => r'7f5f3d0188ad9a3d07ed3fedfcd9539b53a48f18';

@ProviderFor(loadHistory)
final loadHistoryProvider = AutoDisposeFutureProvider<LoadStatistics?>.internal(
  loadHistory,
  name: r'loadHistoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$loadHistoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef LoadHistoryRef = AutoDisposeFutureProviderRef<LoadStatistics?>;
String _$loadSelectionHash() => r'744e24a41638c6d50094504b5ed41e904aebbc0e';

@ProviderFor(LoadSelection)
final loadSelectionProvider =
    AutoDisposeNotifierProvider<LoadSelection, LoadQuery>.internal(
      LoadSelection.new,
      name: r'loadSelectionProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$loadSelectionHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$LoadSelection = AutoDisposeNotifier<LoadQuery>;
String _$historyPeriodHash() => r'54f0c095249aadef96257cb527af8532a919cb46';

@ProviderFor(HistoryPeriod)
final historyPeriodProvider =
    AutoDisposeNotifierProvider<HistoryPeriod, LoadPeriod>.internal(
      HistoryPeriod.new,
      name: r'historyPeriodProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$historyPeriodHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HistoryPeriod = AutoDisposeNotifier<LoadPeriod>;
