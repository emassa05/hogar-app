part of 'suggestion_dtos.dart';

_$SuggestionFactorDtoImpl _$$SuggestionFactorDtoImplFromJson(
  Map<String, dynamic> json,
) => _$SuggestionFactorDtoImpl(
  code: json['code'] as String,
  description: json['description'] as String,
  member: json['member'] == null
      ? null
      : UserReferenceDto.fromJson(json['member'] as Map<String, dynamic>),
  value: (json['value'] as num?)?.toDouble(),
);

Map<String, dynamic> _$$SuggestionFactorDtoImplToJson(
  _$SuggestionFactorDtoImpl instance,
) => <String, dynamic>{
  'code': instance.code,
  'description': instance.description,
  'member': instance.member,
  'value': instance.value,
};

_$SuggestionChangeDtoImpl _$$SuggestionChangeDtoImplFromJson(
  Map<String, dynamic> json,
) => _$SuggestionChangeDtoImpl(
  taskId: json['task_id'] as String,
  participationId: json['participation_id'] as String,
  title: json['title'] as String,
  dueDate: DateTime.parse(json['due_date'] as String),
  from: UserReferenceDto.fromJson(json['from'] as Map<String, dynamic>),
  to: UserReferenceDto.fromJson(json['to'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$SuggestionChangeDtoImplToJson(
  _$SuggestionChangeDtoImpl instance,
) => <String, dynamic>{
  'task_id': instance.taskId,
  'participation_id': instance.participationId,
  'title': instance.title,
  'due_date': instance.dueDate.toIso8601String(),
  'from': instance.from,
  'to': instance.to,
};

_$SuggestionAgreementDtoImpl _$$SuggestionAgreementDtoImplFromJson(
  Map<String, dynamic> json,
) => _$SuggestionAgreementDtoImpl(
  member: UserReferenceDto.fromJson(json['member'] as Map<String, dynamic>),
  decision: $enumDecode(
    _$AgreementDecisionEnumMap,
    json['decision'],
    unknownValue: AgreementDecision.pending,
  ),
  decidedAt: json['decided_at'] == null
      ? null
      : DateTime.parse(json['decided_at'] as String),
);

Map<String, dynamic> _$$SuggestionAgreementDtoImplToJson(
  _$SuggestionAgreementDtoImpl instance,
) => <String, dynamic>{
  'member': instance.member,
  'decision': _$AgreementDecisionEnumMap[instance.decision]!,
  'decided_at': instance.decidedAt?.toIso8601String(),
};

const _$AgreementDecisionEnumMap = {
  AgreementDecision.pending: 'pending',
  AgreementDecision.accepted: 'accepted',
  AgreementDecision.declined: 'declined',
};

_$JustificationDtoImpl _$$JustificationDtoImplFromJson(
  Map<String, dynamic> json,
) => _$JustificationDtoImpl(
  summary: json['summary'] as String,
  factors: (json['factors'] as List<dynamic>)
      .map((e) => SuggestionFactorDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$JustificationDtoImplToJson(
  _$JustificationDtoImpl instance,
) => <String, dynamic>{
  'summary': instance.summary,
  'factors': instance.factors,
};

_$SuggestionDtoImpl _$$SuggestionDtoImplFromJson(
  Map<String, dynamic> json,
) => _$SuggestionDtoImpl(
  id: json['id'] as String,
  status: $enumDecode(
    _$SuggestionStatusEnumMap,
    json['status'],
    unknownValue: SuggestionStatus.obsolete,
  ),
  justification: JustificationDto.fromJson(
    json['justification'] as Map<String, dynamic>,
  ),
  changes: (json['changes'] as List<dynamic>)
      .map((e) => SuggestionChangeDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  agreements: (json['agreements'] as List<dynamic>)
      .map((e) => SuggestionAgreementDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['created_at'] as String),
  resolvedAt: json['resolved_at'] == null
      ? null
      : DateTime.parse(json['resolved_at'] as String),
  resolvedBy: json['resolved_by'] == null
      ? null
      : UserReferenceDto.fromJson(json['resolved_by'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$SuggestionDtoImplToJson(_$SuggestionDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$SuggestionStatusEnumMap[instance.status]!,
      'justification': instance.justification,
      'changes': instance.changes,
      'agreements': instance.agreements,
      'created_at': instance.createdAt.toIso8601String(),
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'resolved_by': instance.resolvedBy,
    };

const _$SuggestionStatusEnumMap = {
  SuggestionStatus.pendingAgreement: 'pending_agreement',
  SuggestionStatus.pendingApproval: 'pending_approval',
  SuggestionStatus.approved: 'approved',
  SuggestionStatus.rejected: 'rejected',
  SuggestionStatus.dismissed: 'dismissed',
  SuggestionStatus.obsolete: 'obsolete',
};

_$SuggestionPageDtoImpl _$$SuggestionPageDtoImplFromJson(
  Map<String, dynamic> json,
) => _$SuggestionPageDtoImpl(
  items: (json['items'] as List<dynamic>)
      .map((e) => SuggestionDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
  generationStatus: $enumDecode(
    _$GenerationStatusEnumMap,
    json['generation_status'],
    unknownValue: GenerationStatus.active,
  ),
);

Map<String, dynamic> _$$SuggestionPageDtoImplToJson(
  _$SuggestionPageDtoImpl instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
  'generation_status': _$GenerationStatusEnumMap[instance.generationStatus]!,
};

const _$GenerationStatusEnumMap = {
  GenerationStatus.active: 'active',
  GenerationStatus.capacityNotConfigured: 'capacity_not_configured',
  GenerationStatus.thresholdNotConfigured: 'threshold_not_configured',
};
