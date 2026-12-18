part of 'notification_controller.dart';

String _$unreadNotificationCountHash() =>
    r'b0b67630629edea44d7047fc92ff9ba7f82b4ac4';

@ProviderFor(unreadNotificationCount)
final unreadNotificationCountProvider = AutoDisposeFutureProvider<int>.internal(
  unreadNotificationCount,
  name: r'unreadNotificationCountProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$unreadNotificationCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef UnreadNotificationCountRef = AutoDisposeFutureProviderRef<int>;
String _$notificationControllerHash() =>
    r'e0244f96a9ecf3d5cb42944a18032e71fec5e9f3';

@ProviderFor(NotificationController)
final notificationControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      NotificationController,
      NotificationFeed
    >.internal(
      NotificationController.new,
      name: r'notificationControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notificationControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NotificationController = AutoDisposeAsyncNotifier<NotificationFeed>;
