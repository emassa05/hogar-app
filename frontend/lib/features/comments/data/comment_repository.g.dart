part of 'comment_repository.dart';

String _$commentRepositoryHash() => r'7339be5b074316327eabd3fe3f0b82278e19fa62';

@ProviderFor(commentRepository)
final commentRepositoryProvider = Provider<CommentRepository>.internal(
  commentRepository,
  name: r'commentRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$commentRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef CommentRepositoryRef = ProviderRef<CommentRepository>;
