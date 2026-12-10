part of 'suggestion_repository_impl.dart';

String _$suggestionRepositoryHash() =>
    r'fc6fb89f5dab29bdc827bc60653e7c290e8e1c92';

@ProviderFor(suggestionRepository)
final suggestionRepositoryProvider = Provider<SuggestionRepository>.internal(
  suggestionRepository,
  name: r'suggestionRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$suggestionRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
typedef SuggestionRepositoryRef = ProviderRef<SuggestionRepository>;
