part of 'household_controller.dart';

String _$householdListHash() => r'a056a108ad12f48c25230553993566f6f820c264';

@ProviderFor(householdList)
final householdListProvider =
    AutoDisposeFutureProvider<List<HouseholdSummary>>.internal(
      householdList,
      name: r'householdListProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$householdListHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef HouseholdListRef = AutoDisposeFutureProviderRef<List<HouseholdSummary>>;
String _$activeHouseholdHash() => r'2dff7ed12063c8659f9fdd9f0ffae3e838c42d01';

@ProviderFor(activeHousehold)
final activeHouseholdProvider =
    AutoDisposeFutureProvider<HouseholdDetail?>.internal(
      activeHousehold,
      name: r'activeHouseholdProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activeHouseholdHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef ActiveHouseholdRef = AutoDisposeFutureProviderRef<HouseholdDetail?>;
String _$householdControllerHash() =>
    r'57c8583d42642284a11304566b6c0b47a8ba6aa4';

@ProviderFor(HouseholdController)
final householdControllerProvider =
    NotifierProvider<HouseholdController, HouseholdFlowState>.internal(
      HouseholdController.new,
      name: r'householdControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$householdControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HouseholdController = Notifier<HouseholdFlowState>;
