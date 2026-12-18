import 'package:freezed_annotation/freezed_annotation.dart';
import '../../templates/domain/template_entities.dart';
part 'suggestion_entities.freezed.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum SuggestionStatus {
  pendingAgreement,
  pendingApproval,
  approved,
  rejected,
  dismissed,
  obsolete,
}

enum AgreementDecision { pending, accepted, declined }

@JsonEnum(fieldRename: FieldRename.snake)
enum GenerationStatus { active, capacityNotConfigured, thresholdNotConfigured }

@freezed
class SuggestionFactor with _$SuggestionFactor {
  const factory SuggestionFactor({
    required String code,
    required String description,
    required UserReference? member,
    required double? value,
  }) = _SuggestionFactor;
}

@freezed
class SuggestionChange with _$SuggestionChange {
  const factory SuggestionChange({
    required String taskId,
    required String participationId,
    required String title,
    required DateTime dueDate,
    required UserReference from,
    required UserReference to,
  }) = _SuggestionChange;
}

@freezed
class SuggestionAgreement with _$SuggestionAgreement {
  const factory SuggestionAgreement({
    required UserReference member,
    required AgreementDecision decision,
    required DateTime? decidedAt,
  }) = _SuggestionAgreement;
}

@freezed
class Suggestion with _$Suggestion {
  const Suggestion._();
  const factory Suggestion({
    required String id,
    required SuggestionStatus status,
    required String summary,
    required List<SuggestionFactor> factors,
    required List<SuggestionChange> changes,
    required List<SuggestionAgreement> agreements,
    required DateTime createdAt,
    required DateTime? resolvedAt,
    required UserReference? resolvedBy,
  }) = _Suggestion;

  bool get isOpen =>
      status == SuggestionStatus.pendingAgreement ||
      status == SuggestionStatus.pendingApproval;

  AgreementDecision? decisionOf(String userId) {
    for (final agreement in agreements) {
      if (agreement.member.userId == userId) return agreement.decision;
    }
    return null;
  }

  List<UserReference> get awaiting => [
    for (final agreement in agreements)
      if (agreement.decision == AgreementDecision.pending) agreement.member,
  ];
}

@freezed
class SuggestionPage with _$SuggestionPage {
  const factory SuggestionPage({
    required List<Suggestion> items,
    required String? nextCursor,
    required GenerationStatus generationStatus,
  }) = _SuggestionPage;
}
