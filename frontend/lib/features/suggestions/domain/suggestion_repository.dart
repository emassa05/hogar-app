import '../../../core/result/result.dart';
import 'suggestion_entities.dart';

abstract interface class SuggestionRepository {
  Future<Result<SuggestionPage>> list(
    String householdId, {
    List<SuggestionStatus> statuses,
  });
  Future<Result<Suggestion>> respond(
    String householdId,
    String suggestionId, {
    required bool accept,
  });
  Future<Result<Suggestion>> approve(
    String householdId,
    String suggestionId,
    String actionKey,
  );
  Future<Result<Suggestion>> dismiss(String householdId, String suggestionId);
}
