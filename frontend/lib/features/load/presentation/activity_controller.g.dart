part of 'activity_controller.dart';

String _$activityFilterHash() => r'77a6fc7dd8f9f2ba86af8facf0e21cc7959f9e1c';

@ProviderFor(ActivityFilter)
final activityFilterProvider =
    AutoDisposeNotifierProvider<ActivityFilter, ActivityQuery>.internal(
      ActivityFilter.new,
      name: r'activityFilterProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activityFilterHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ActivityFilter = AutoDisposeNotifier<ActivityQuery>;
String _$householdActivityHash() => r'b2f5814aae231c914450bf207210c2df2ee26d14';

@ProviderFor(HouseholdActivity)
final householdActivityProvider =
    AutoDisposeAsyncNotifierProvider<HouseholdActivity, ActivityFeed>.internal(
      HouseholdActivity.new,
      name: r'householdActivityProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$householdActivityHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HouseholdActivity = AutoDisposeAsyncNotifier<ActivityFeed>;
