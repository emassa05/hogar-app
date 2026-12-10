import 'package:freezed_annotation/freezed_annotation.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/suggestion_entities.dart';
part 'suggestion_dtos.freezed.dart';
part 'suggestion_dtos.g.dart';

@freezed
class SuggestionFactorDto with _$SuggestionFactorDto {
  const SuggestionFactorDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuggestionFactorDto({
    required String code,
    required String description,
    required UserReferenceDto? member,
    required double? value,
  }) = _SuggestionFactorDto;
  factory SuggestionFactorDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestionFactorDtoFromJson(json);
  SuggestionFactor toDomain() => SuggestionFactor(
    code: code,
    description: description,
    member: member?.toDomain(),
    value: value,
  );
}

@freezed
class SuggestionChangeDto with _$SuggestionChangeDto {
  const SuggestionChangeDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuggestionChangeDto({
    required String taskId,
    required String participationId,
    required String title,
    required DateTime dueDate,
    required UserReferenceDto from,
    required UserReferenceDto to,
  }) = _SuggestionChangeDto;
  factory SuggestionChangeDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestionChangeDtoFromJson(json);
  SuggestionChange toDomain() => SuggestionChange(
    taskId: taskId,
    participationId: participationId,
    title: title,
    dueDate: dueDate,
    from: from.toDomain(),
    to: to.toDomain(),
  );
}

@freezed
class SuggestionAgreementDto with _$SuggestionAgreementDto {
  const SuggestionAgreementDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuggestionAgreementDto({
    required UserReferenceDto member,
    @JsonKey(unknownEnumValue: AgreementDecision.pending)
    required AgreementDecision decision,
    required DateTime? decidedAt,
  }) = _SuggestionAgreementDto;
  factory SuggestionAgreementDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestionAgreementDtoFromJson(json);
  SuggestionAgreement toDomain() => SuggestionAgreement(
    member: member.toDomain(),
    decision: decision,
    decidedAt: decidedAt,
  );
}

@freezed
class JustificationDto with _$JustificationDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory JustificationDto({
    required String summary,
    required List<SuggestionFactorDto> factors,
  }) = _JustificationDto;
  factory JustificationDto.fromJson(Map<String, dynamic> json) =>
      _$JustificationDtoFromJson(json);
}

@freezed
class SuggestionDto with _$SuggestionDto {
  const SuggestionDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuggestionDto({
    required String id,
    @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
    required SuggestionStatus status,
    required JustificationDto justification,
    required List<SuggestionChangeDto> changes,
    required List<SuggestionAgreementDto> agreements,
    required DateTime createdAt,
    required DateTime? resolvedAt,
    required UserReferenceDto? resolvedBy,
  }) = _SuggestionDto;
  factory SuggestionDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestionDtoFromJson(json);
  Suggestion toDomain() => Suggestion(
    id: id,
    status: status,
    summary: justification.summary,
    factors: List.unmodifiable(
      justification.factors.map((value) => value.toDomain()),
    ),
    changes: List.unmodifiable(changes.map((value) => value.toDomain())),
    agreements: List.unmodifiable(agreements.map((value) => value.toDomain())),
    createdAt: createdAt,
    resolvedAt: resolvedAt,
    resolvedBy: resolvedBy?.toDomain(),
  );
}

@freezed
class SuggestionPageDto with _$SuggestionPageDto {
  const SuggestionPageDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SuggestionPageDto({
    required List<SuggestionDto> items,
    required String? nextCursor,
    @JsonKey(unknownEnumValue: GenerationStatus.active)
    required GenerationStatus generationStatus,
  }) = _SuggestionPageDto;
  factory SuggestionPageDto.fromJson(Map<String, dynamic> json) =>
      _$SuggestionPageDtoFromJson(json);
  SuggestionPage toDomain() => SuggestionPage(
    items: List.unmodifiable(items.map((value) => value.toDomain())),
    nextCursor: nextCursor,
    generationStatus: generationStatus,
  );
}
