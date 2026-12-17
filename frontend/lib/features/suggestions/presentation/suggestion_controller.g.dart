part of 'suggestion_controller.dart';

String _$suggestionControllerHash() =>
    r'26d16ab07027048fc7054e65b5cb100dc8d8b1ea';

@ProviderFor(SuggestionController)
final suggestionControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      SuggestionController,
      SuggestionBoard?
    >.internal(
      SuggestionController.new,
      name: r'suggestionControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$suggestionControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SuggestionController = AutoDisposeAsyncNotifier<SuggestionBoard?>;
