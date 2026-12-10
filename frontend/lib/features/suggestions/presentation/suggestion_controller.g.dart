part of 'suggestion_controller.dart';

String _$suggestionControllerHash() =>
    r'e84111c5648d3a7de9290377169c0a4f036db9b6';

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
