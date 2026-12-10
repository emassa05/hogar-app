import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/suggestion_entities.dart';
import '../domain/suggestion_repository.dart';
import 'suggestion_remote_data_source.dart';
part 'suggestion_repository_impl.g.dart';

class SuggestionRepositoryImpl implements SuggestionRepository {
  const SuggestionRepositoryImpl(this.remote);
  final SuggestionRemoteDataSource remote;

  @override
  Future<Result<SuggestionPage>> list(
    String householdId, {
    List<SuggestionStatus> statuses = const [],
  }) => capture(
    () async => (await remote.list(
      householdId,
      statuses: [for (final status in statuses) _statusName(status)],
    )).toDomain(),
  );

  @override
  Future<Result<Suggestion>> respond(
    String householdId,
    String suggestionId, {
    required bool accept,
  }) => capture(
    () async => (await remote.respond(
      householdId,
      suggestionId,
      accept: accept,
    )).toDomain(),
  );

  @override
  Future<Result<Suggestion>> approve(
    String householdId,
    String suggestionId,
    String actionKey,
  ) => capture(
    () async =>
        (await remote.approve(householdId, suggestionId, actionKey)).toDomain(),
  );

  @override
  Future<Result<Suggestion>> dismiss(String householdId, String suggestionId) =>
      capture(
        () async =>
            (await remote.dismiss(householdId, suggestionId)).toDomain(),
      );

  static String _statusName(SuggestionStatus status) =>
      status.name.replaceAllMapped(
        RegExp('[A-Z]'),
        (match) => '_${match[0]!.toLowerCase()}',
      );
}

@Riverpod(keepAlive: true)
SuggestionRepository suggestionRepository(Ref ref) => SuggestionRepositoryImpl(
  SuggestionRemoteDataSource(ref.watch(dioClientProvider)),
);
