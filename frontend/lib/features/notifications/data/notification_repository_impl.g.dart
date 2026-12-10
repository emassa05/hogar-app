part of 'notification_repository_impl.dart';

String _$notificationRepositoryHash() =>
    r'13a577cb28571efb460de5a9df8967869f72b422';

@ProviderFor(notificationRepository)
final notificationRepositoryProvider =
    Provider<NotificationRepository>.internal(
      notificationRepository,
      name: r'notificationRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notificationRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef NotificationRepositoryRef = ProviderRef<NotificationRepository>;
