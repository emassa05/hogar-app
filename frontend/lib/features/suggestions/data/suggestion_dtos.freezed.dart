part of 'suggestion_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SuggestionFactorDto _$SuggestionFactorDtoFromJson(Map<String, dynamic> json) {
  return _SuggestionFactorDto.fromJson(json);
}

mixin _$SuggestionFactorDto {
  String get code => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  UserReferenceDto? get member => throw _privateConstructorUsedError;
  double? get value => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionFactorDtoCopyWith<SuggestionFactorDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionFactorDtoCopyWith<$Res> {
  factory $SuggestionFactorDtoCopyWith(
    SuggestionFactorDto value,
    $Res Function(SuggestionFactorDto) then,
  ) = _$SuggestionFactorDtoCopyWithImpl<$Res, SuggestionFactorDto>;
  @useResult
  $Res call({
    String code,
    String description,
    UserReferenceDto? member,
    double? value,
  });

  $UserReferenceDtoCopyWith<$Res>? get member;
}

class _$SuggestionFactorDtoCopyWithImpl<$Res, $Val extends SuggestionFactorDto>
    implements $SuggestionFactorDtoCopyWith<$Res> {
  _$SuggestionFactorDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? description = null,
    Object? member = freezed,
    Object? value = freezed,
  }) {
    return _then(
      _value.copyWith(
            code: null == code ? _value.code : code as String,
            description: null == description
                ? _value.description
                : description as String,
            member: freezed == member
                ? _value.member
                : member as UserReferenceDto?,
            value: freezed == value ? _value.value : value as double?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res>? get member {
    if (_value.member == null) {
      return null;
    }

    return $UserReferenceDtoCopyWith<$Res>(_value.member!, (value) {
      return _then(_value.copyWith(member: value) as $Val);
    });
  }
}

abstract class _$$SuggestionFactorDtoImplCopyWith<$Res>
    implements $SuggestionFactorDtoCopyWith<$Res> {
  factory _$$SuggestionFactorDtoImplCopyWith(
    _$SuggestionFactorDtoImpl value,
    $Res Function(_$SuggestionFactorDtoImpl) then,
  ) = __$$SuggestionFactorDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String code,
    String description,
    UserReferenceDto? member,
    double? value,
  });

  @override
  $UserReferenceDtoCopyWith<$Res>? get member;
}

class __$$SuggestionFactorDtoImplCopyWithImpl<$Res>
    extends _$SuggestionFactorDtoCopyWithImpl<$Res, _$SuggestionFactorDtoImpl>
    implements _$$SuggestionFactorDtoImplCopyWith<$Res> {
  __$$SuggestionFactorDtoImplCopyWithImpl(
    _$SuggestionFactorDtoImpl _value,
    $Res Function(_$SuggestionFactorDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? description = null,
    Object? member = freezed,
    Object? value = freezed,
  }) {
    return _then(
      _$SuggestionFactorDtoImpl(
        code: null == code ? _value.code : code as String,
        description: null == description
            ? _value.description
            : description as String,
        member: freezed == member ? _value.member : member as UserReferenceDto?,
        value: freezed == value ? _value.value : value as double?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SuggestionFactorDtoImpl extends _SuggestionFactorDto {
  const _$SuggestionFactorDtoImpl({
    required this.code,
    required this.description,
    required this.member,
    required this.value,
  }) : super._();

  factory _$SuggestionFactorDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuggestionFactorDtoImplFromJson(json);

  @override
  final String code;
  @override
  final String description;
  @override
  final UserReferenceDto? member;
  @override
  final double? value;

  @override
  String toString() {
    return 'SuggestionFactorDto(code: $code, description: $description, member: $member, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionFactorDtoImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, code, description, member, value);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionFactorDtoImplCopyWith<_$SuggestionFactorDtoImpl> get copyWith =>
      __$$SuggestionFactorDtoImplCopyWithImpl<_$SuggestionFactorDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SuggestionFactorDtoImplToJson(this);
  }
}

abstract class _SuggestionFactorDto extends SuggestionFactorDto {
  const factory _SuggestionFactorDto({
    required final String code,
    required final String description,
    required final UserReferenceDto? member,
    required final double? value,
  }) = _$SuggestionFactorDtoImpl;
  const _SuggestionFactorDto._() : super._();

  factory _SuggestionFactorDto.fromJson(Map<String, dynamic> json) =
      _$SuggestionFactorDtoImpl.fromJson;

  @override
  String get code;
  @override
  String get description;
  @override
  UserReferenceDto? get member;
  @override
  double? get value;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionFactorDtoImplCopyWith<_$SuggestionFactorDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SuggestionChangeDto _$SuggestionChangeDtoFromJson(Map<String, dynamic> json) {
  return _SuggestionChangeDto.fromJson(json);
}

mixin _$SuggestionChangeDto {
  String get taskId => throw _privateConstructorUsedError;
  String get participationId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  UserReferenceDto get from => throw _privateConstructorUsedError;
  UserReferenceDto get to => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionChangeDtoCopyWith<SuggestionChangeDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionChangeDtoCopyWith<$Res> {
  factory $SuggestionChangeDtoCopyWith(
    SuggestionChangeDto value,
    $Res Function(SuggestionChangeDto) then,
  ) = _$SuggestionChangeDtoCopyWithImpl<$Res, SuggestionChangeDto>;
  @useResult
  $Res call({
    String taskId,
    String participationId,
    String title,
    DateTime dueDate,
    UserReferenceDto from,
    UserReferenceDto to,
  });

  $UserReferenceDtoCopyWith<$Res> get from;
  $UserReferenceDtoCopyWith<$Res> get to;
}

class _$SuggestionChangeDtoCopyWithImpl<$Res, $Val extends SuggestionChangeDto>
    implements $SuggestionChangeDtoCopyWith<$Res> {
  _$SuggestionChangeDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? participationId = null,
    Object? title = null,
    Object? dueDate = null,
    Object? from = null,
    Object? to = null,
  }) {
    return _then(
      _value.copyWith(
            taskId: null == taskId ? _value.taskId : taskId as String,
            participationId: null == participationId
                ? _value.participationId
                : participationId as String,
            title: null == title ? _value.title : title as String,
            dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
            from: null == from ? _value.from : from as UserReferenceDto,
            to: null == to ? _value.to : to as UserReferenceDto,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res> get from {
    return $UserReferenceDtoCopyWith<$Res>(_value.from, (value) {
      return _then(_value.copyWith(from: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res> get to {
    return $UserReferenceDtoCopyWith<$Res>(_value.to, (value) {
      return _then(_value.copyWith(to: value) as $Val);
    });
  }
}

abstract class _$$SuggestionChangeDtoImplCopyWith<$Res>
    implements $SuggestionChangeDtoCopyWith<$Res> {
  factory _$$SuggestionChangeDtoImplCopyWith(
    _$SuggestionChangeDtoImpl value,
    $Res Function(_$SuggestionChangeDtoImpl) then,
  ) = __$$SuggestionChangeDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String taskId,
    String participationId,
    String title,
    DateTime dueDate,
    UserReferenceDto from,
    UserReferenceDto to,
  });

  @override
  $UserReferenceDtoCopyWith<$Res> get from;
  @override
  $UserReferenceDtoCopyWith<$Res> get to;
}

class __$$SuggestionChangeDtoImplCopyWithImpl<$Res>
    extends _$SuggestionChangeDtoCopyWithImpl<$Res, _$SuggestionChangeDtoImpl>
    implements _$$SuggestionChangeDtoImplCopyWith<$Res> {
  __$$SuggestionChangeDtoImplCopyWithImpl(
    _$SuggestionChangeDtoImpl _value,
    $Res Function(_$SuggestionChangeDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? participationId = null,
    Object? title = null,
    Object? dueDate = null,
    Object? from = null,
    Object? to = null,
  }) {
    return _then(
      _$SuggestionChangeDtoImpl(
        taskId: null == taskId ? _value.taskId : taskId as String,
        participationId: null == participationId
            ? _value.participationId
            : participationId as String,
        title: null == title ? _value.title : title as String,
        dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
        from: null == from ? _value.from : from as UserReferenceDto,
        to: null == to ? _value.to : to as UserReferenceDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SuggestionChangeDtoImpl extends _SuggestionChangeDto {
  const _$SuggestionChangeDtoImpl({
    required this.taskId,
    required this.participationId,
    required this.title,
    required this.dueDate,
    required this.from,
    required this.to,
  }) : super._();

  factory _$SuggestionChangeDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuggestionChangeDtoImplFromJson(json);

  @override
  final String taskId;
  @override
  final String participationId;
  @override
  final String title;
  @override
  final DateTime dueDate;
  @override
  final UserReferenceDto from;
  @override
  final UserReferenceDto to;

  @override
  String toString() {
    return 'SuggestionChangeDto(taskId: $taskId, participationId: $participationId, title: $title, dueDate: $dueDate, from: $from, to: $to)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionChangeDtoImpl &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.participationId, participationId) ||
                other.participationId == participationId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.from, from) || other.from == from) &&
            (identical(other.to, to) || other.to == to));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    taskId,
    participationId,
    title,
    dueDate,
    from,
    to,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionChangeDtoImplCopyWith<_$SuggestionChangeDtoImpl> get copyWith =>
      __$$SuggestionChangeDtoImplCopyWithImpl<_$SuggestionChangeDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SuggestionChangeDtoImplToJson(this);
  }
}

abstract class _SuggestionChangeDto extends SuggestionChangeDto {
  const factory _SuggestionChangeDto({
    required final String taskId,
    required final String participationId,
    required final String title,
    required final DateTime dueDate,
    required final UserReferenceDto from,
    required final UserReferenceDto to,
  }) = _$SuggestionChangeDtoImpl;
  const _SuggestionChangeDto._() : super._();

  factory _SuggestionChangeDto.fromJson(Map<String, dynamic> json) =
      _$SuggestionChangeDtoImpl.fromJson;

  @override
  String get taskId;
  @override
  String get participationId;
  @override
  String get title;
  @override
  DateTime get dueDate;
  @override
  UserReferenceDto get from;
  @override
  UserReferenceDto get to;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionChangeDtoImplCopyWith<_$SuggestionChangeDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SuggestionAgreementDto _$SuggestionAgreementDtoFromJson(
  Map<String, dynamic> json,
) {
  return _SuggestionAgreementDto.fromJson(json);
}

mixin _$SuggestionAgreementDto {
  UserReferenceDto get member => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: AgreementDecision.pending)
  AgreementDecision get decision => throw _privateConstructorUsedError;
  DateTime? get decidedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionAgreementDtoCopyWith<SuggestionAgreementDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionAgreementDtoCopyWith<$Res> {
  factory $SuggestionAgreementDtoCopyWith(
    SuggestionAgreementDto value,
    $Res Function(SuggestionAgreementDto) then,
  ) = _$SuggestionAgreementDtoCopyWithImpl<$Res, SuggestionAgreementDto>;
  @useResult
  $Res call({
    UserReferenceDto member,
    @JsonKey(unknownEnumValue: AgreementDecision.pending)
    AgreementDecision decision,
    DateTime? decidedAt,
  });

  $UserReferenceDtoCopyWith<$Res> get member;
}

class _$SuggestionAgreementDtoCopyWithImpl<
  $Res,
  $Val extends SuggestionAgreementDto
>
    implements $SuggestionAgreementDtoCopyWith<$Res> {
  _$SuggestionAgreementDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? decision = null,
    Object? decidedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReferenceDto,
            decision: null == decision
                ? _value.decision
                : decision as AgreementDecision,
            decidedAt: freezed == decidedAt
                ? _value.decidedAt
                : decidedAt as DateTime?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res> get member {
    return $UserReferenceDtoCopyWith<$Res>(_value.member, (value) {
      return _then(_value.copyWith(member: value) as $Val);
    });
  }
}

abstract class _$$SuggestionAgreementDtoImplCopyWith<$Res>
    implements $SuggestionAgreementDtoCopyWith<$Res> {
  factory _$$SuggestionAgreementDtoImplCopyWith(
    _$SuggestionAgreementDtoImpl value,
    $Res Function(_$SuggestionAgreementDtoImpl) then,
  ) = __$$SuggestionAgreementDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReferenceDto member,
    @JsonKey(unknownEnumValue: AgreementDecision.pending)
    AgreementDecision decision,
    DateTime? decidedAt,
  });

  @override
  $UserReferenceDtoCopyWith<$Res> get member;
}

class __$$SuggestionAgreementDtoImplCopyWithImpl<$Res>
    extends
        _$SuggestionAgreementDtoCopyWithImpl<$Res, _$SuggestionAgreementDtoImpl>
    implements _$$SuggestionAgreementDtoImplCopyWith<$Res> {
  __$$SuggestionAgreementDtoImplCopyWithImpl(
    _$SuggestionAgreementDtoImpl _value,
    $Res Function(_$SuggestionAgreementDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? decision = null,
    Object? decidedAt = freezed,
  }) {
    return _then(
      _$SuggestionAgreementDtoImpl(
        member: null == member ? _value.member : member as UserReferenceDto,
        decision: null == decision
            ? _value.decision
            : decision as AgreementDecision,
        decidedAt: freezed == decidedAt
            ? _value.decidedAt
            : decidedAt as DateTime?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SuggestionAgreementDtoImpl extends _SuggestionAgreementDto {
  const _$SuggestionAgreementDtoImpl({
    required this.member,
    @JsonKey(unknownEnumValue: AgreementDecision.pending)
    required this.decision,
    required this.decidedAt,
  }) : super._();

  factory _$SuggestionAgreementDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuggestionAgreementDtoImplFromJson(json);

  @override
  final UserReferenceDto member;
  @override
  @JsonKey(unknownEnumValue: AgreementDecision.pending)
  final AgreementDecision decision;
  @override
  final DateTime? decidedAt;

  @override
  String toString() {
    return 'SuggestionAgreementDto(member: $member, decision: $decision, decidedAt: $decidedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionAgreementDtoImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.decision, decision) ||
                other.decision == decision) &&
            (identical(other.decidedAt, decidedAt) ||
                other.decidedAt == decidedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, member, decision, decidedAt);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionAgreementDtoImplCopyWith<_$SuggestionAgreementDtoImpl>
  get copyWith =>
      __$$SuggestionAgreementDtoImplCopyWithImpl<_$SuggestionAgreementDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SuggestionAgreementDtoImplToJson(this);
  }
}

abstract class _SuggestionAgreementDto extends SuggestionAgreementDto {
  const factory _SuggestionAgreementDto({
    required final UserReferenceDto member,
    @JsonKey(unknownEnumValue: AgreementDecision.pending)
    required final AgreementDecision decision,
    required final DateTime? decidedAt,
  }) = _$SuggestionAgreementDtoImpl;
  const _SuggestionAgreementDto._() : super._();

  factory _SuggestionAgreementDto.fromJson(Map<String, dynamic> json) =
      _$SuggestionAgreementDtoImpl.fromJson;

  @override
  UserReferenceDto get member;
  @override
  @JsonKey(unknownEnumValue: AgreementDecision.pending)
  AgreementDecision get decision;
  @override
  DateTime? get decidedAt;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionAgreementDtoImplCopyWith<_$SuggestionAgreementDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}

JustificationDto _$JustificationDtoFromJson(Map<String, dynamic> json) {
  return _JustificationDto.fromJson(json);
}

mixin _$JustificationDto {
  String get summary => throw _privateConstructorUsedError;
  List<SuggestionFactorDto> get factors => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $JustificationDtoCopyWith<JustificationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $JustificationDtoCopyWith<$Res> {
  factory $JustificationDtoCopyWith(
    JustificationDto value,
    $Res Function(JustificationDto) then,
  ) = _$JustificationDtoCopyWithImpl<$Res, JustificationDto>;
  @useResult
  $Res call({String summary, List<SuggestionFactorDto> factors});
}

class _$JustificationDtoCopyWithImpl<$Res, $Val extends JustificationDto>
    implements $JustificationDtoCopyWith<$Res> {
  _$JustificationDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? summary = null, Object? factors = null}) {
    return _then(
      _value.copyWith(
            summary: null == summary ? _value.summary : summary as String,
            factors: null == factors
                ? _value.factors
                : factors as List<SuggestionFactorDto>,
          )
          as $Val,
    );
  }
}

abstract class _$$JustificationDtoImplCopyWith<$Res>
    implements $JustificationDtoCopyWith<$Res> {
  factory _$$JustificationDtoImplCopyWith(
    _$JustificationDtoImpl value,
    $Res Function(_$JustificationDtoImpl) then,
  ) = __$$JustificationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String summary, List<SuggestionFactorDto> factors});
}

class __$$JustificationDtoImplCopyWithImpl<$Res>
    extends _$JustificationDtoCopyWithImpl<$Res, _$JustificationDtoImpl>
    implements _$$JustificationDtoImplCopyWith<$Res> {
  __$$JustificationDtoImplCopyWithImpl(
    _$JustificationDtoImpl _value,
    $Res Function(_$JustificationDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? summary = null, Object? factors = null}) {
    return _then(
      _$JustificationDtoImpl(
        summary: null == summary ? _value.summary : summary as String,
        factors: null == factors
            ? _value._factors
            : factors as List<SuggestionFactorDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$JustificationDtoImpl implements _JustificationDto {
  const _$JustificationDtoImpl({
    required this.summary,
    required final List<SuggestionFactorDto> factors,
  }) : _factors = factors;

  factory _$JustificationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$JustificationDtoImplFromJson(json);

  @override
  final String summary;
  final List<SuggestionFactorDto> _factors;
  @override
  List<SuggestionFactorDto> get factors {
    if (_factors is EqualUnmodifiableListView) return _factors;
    return EqualUnmodifiableListView(_factors);
  }

  @override
  String toString() {
    return 'JustificationDto(summary: $summary, factors: $factors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JustificationDtoImpl &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._factors, _factors));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    summary,
    const DeepCollectionEquality().hash(_factors),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$JustificationDtoImplCopyWith<_$JustificationDtoImpl> get copyWith =>
      __$$JustificationDtoImplCopyWithImpl<_$JustificationDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$JustificationDtoImplToJson(this);
  }
}

abstract class _JustificationDto implements JustificationDto {
  const factory _JustificationDto({
    required final String summary,
    required final List<SuggestionFactorDto> factors,
  }) = _$JustificationDtoImpl;

  factory _JustificationDto.fromJson(Map<String, dynamic> json) =
      _$JustificationDtoImpl.fromJson;

  @override
  String get summary;
  @override
  List<SuggestionFactorDto> get factors;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$JustificationDtoImplCopyWith<_$JustificationDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SuggestionDto _$SuggestionDtoFromJson(Map<String, dynamic> json) {
  return _SuggestionDto.fromJson(json);
}

mixin _$SuggestionDto {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
  SuggestionStatus get status => throw _privateConstructorUsedError;
  JustificationDto get justification => throw _privateConstructorUsedError;
  List<SuggestionChangeDto> get changes => throw _privateConstructorUsedError;
  List<SuggestionAgreementDto> get agreements =>
      throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get resolvedAt => throw _privateConstructorUsedError;
  UserReferenceDto? get resolvedBy => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionDtoCopyWith<SuggestionDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionDtoCopyWith<$Res> {
  factory $SuggestionDtoCopyWith(
    SuggestionDto value,
    $Res Function(SuggestionDto) then,
  ) = _$SuggestionDtoCopyWithImpl<$Res, SuggestionDto>;
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
    SuggestionStatus status,
    JustificationDto justification,
    List<SuggestionChangeDto> changes,
    List<SuggestionAgreementDto> agreements,
    DateTime createdAt,
    DateTime? resolvedAt,
    UserReferenceDto? resolvedBy,
  });

  $JustificationDtoCopyWith<$Res> get justification;
  $UserReferenceDtoCopyWith<$Res>? get resolvedBy;
}

class _$SuggestionDtoCopyWithImpl<$Res, $Val extends SuggestionDto>
    implements $SuggestionDtoCopyWith<$Res> {
  _$SuggestionDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? status = null,
    Object? justification = null,
    Object? changes = null,
    Object? agreements = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
    Object? resolvedBy = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            status: null == status ? _value.status : status as SuggestionStatus,
            justification: null == justification
                ? _value.justification
                : justification as JustificationDto,
            changes: null == changes
                ? _value.changes
                : changes as List<SuggestionChangeDto>,
            agreements: null == agreements
                ? _value.agreements
                : agreements as List<SuggestionAgreementDto>,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt as DateTime,
            resolvedAt: freezed == resolvedAt
                ? _value.resolvedAt
                : resolvedAt as DateTime?,
            resolvedBy: freezed == resolvedBy
                ? _value.resolvedBy
                : resolvedBy as UserReferenceDto?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $JustificationDtoCopyWith<$Res> get justification {
    return $JustificationDtoCopyWith<$Res>(_value.justification, (value) {
      return _then(_value.copyWith(justification: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res>? get resolvedBy {
    if (_value.resolvedBy == null) {
      return null;
    }

    return $UserReferenceDtoCopyWith<$Res>(_value.resolvedBy!, (value) {
      return _then(_value.copyWith(resolvedBy: value) as $Val);
    });
  }
}

abstract class _$$SuggestionDtoImplCopyWith<$Res>
    implements $SuggestionDtoCopyWith<$Res> {
  factory _$$SuggestionDtoImplCopyWith(
    _$SuggestionDtoImpl value,
    $Res Function(_$SuggestionDtoImpl) then,
  ) = __$$SuggestionDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
    SuggestionStatus status,
    JustificationDto justification,
    List<SuggestionChangeDto> changes,
    List<SuggestionAgreementDto> agreements,
    DateTime createdAt,
    DateTime? resolvedAt,
    UserReferenceDto? resolvedBy,
  });

  @override
  $JustificationDtoCopyWith<$Res> get justification;
  @override
  $UserReferenceDtoCopyWith<$Res>? get resolvedBy;
}

class __$$SuggestionDtoImplCopyWithImpl<$Res>
    extends _$SuggestionDtoCopyWithImpl<$Res, _$SuggestionDtoImpl>
    implements _$$SuggestionDtoImplCopyWith<$Res> {
  __$$SuggestionDtoImplCopyWithImpl(
    _$SuggestionDtoImpl _value,
    $Res Function(_$SuggestionDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? status = null,
    Object? justification = null,
    Object? changes = null,
    Object? agreements = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
    Object? resolvedBy = freezed,
  }) {
    return _then(
      _$SuggestionDtoImpl(
        id: null == id ? _value.id : id as String,
        status: null == status ? _value.status : status as SuggestionStatus,
        justification: null == justification
            ? _value.justification
            : justification as JustificationDto,
        changes: null == changes
            ? _value._changes
            : changes as List<SuggestionChangeDto>,
        agreements: null == agreements
            ? _value._agreements
            : agreements as List<SuggestionAgreementDto>,
        createdAt: null == createdAt ? _value.createdAt : createdAt as DateTime,
        resolvedAt: freezed == resolvedAt
            ? _value.resolvedAt
            : resolvedAt as DateTime?,
        resolvedBy: freezed == resolvedBy
            ? _value.resolvedBy
            : resolvedBy as UserReferenceDto?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SuggestionDtoImpl extends _SuggestionDto {
  const _$SuggestionDtoImpl({
    required this.id,
    @JsonKey(unknownEnumValue: SuggestionStatus.obsolete) required this.status,
    required this.justification,
    required final List<SuggestionChangeDto> changes,
    required final List<SuggestionAgreementDto> agreements,
    required this.createdAt,
    required this.resolvedAt,
    required this.resolvedBy,
  }) : _changes = changes,
       _agreements = agreements,
       super._();

  factory _$SuggestionDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuggestionDtoImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
  final SuggestionStatus status;
  @override
  final JustificationDto justification;
  final List<SuggestionChangeDto> _changes;
  @override
  List<SuggestionChangeDto> get changes {
    if (_changes is EqualUnmodifiableListView) return _changes;
    return EqualUnmodifiableListView(_changes);
  }

  final List<SuggestionAgreementDto> _agreements;
  @override
  List<SuggestionAgreementDto> get agreements {
    if (_agreements is EqualUnmodifiableListView) return _agreements;
    return EqualUnmodifiableListView(_agreements);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime? resolvedAt;
  @override
  final UserReferenceDto? resolvedBy;

  @override
  String toString() {
    return 'SuggestionDto(id: $id, status: $status, justification: $justification, changes: $changes, agreements: $agreements, createdAt: $createdAt, resolvedAt: $resolvedAt, resolvedBy: $resolvedBy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.justification, justification) ||
                other.justification == justification) &&
            const DeepCollectionEquality().equals(other._changes, _changes) &&
            const DeepCollectionEquality().equals(
              other._agreements,
              _agreements,
            ) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.resolvedAt, resolvedAt) ||
                other.resolvedAt == resolvedAt) &&
            (identical(other.resolvedBy, resolvedBy) ||
                other.resolvedBy == resolvedBy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    status,
    justification,
    const DeepCollectionEquality().hash(_changes),
    const DeepCollectionEquality().hash(_agreements),
    createdAt,
    resolvedAt,
    resolvedBy,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionDtoImplCopyWith<_$SuggestionDtoImpl> get copyWith =>
      __$$SuggestionDtoImplCopyWithImpl<_$SuggestionDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SuggestionDtoImplToJson(this);
  }
}

abstract class _SuggestionDto extends SuggestionDto {
  const factory _SuggestionDto({
    required final String id,
    @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
    required final SuggestionStatus status,
    required final JustificationDto justification,
    required final List<SuggestionChangeDto> changes,
    required final List<SuggestionAgreementDto> agreements,
    required final DateTime createdAt,
    required final DateTime? resolvedAt,
    required final UserReferenceDto? resolvedBy,
  }) = _$SuggestionDtoImpl;
  const _SuggestionDto._() : super._();

  factory _SuggestionDto.fromJson(Map<String, dynamic> json) =
      _$SuggestionDtoImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(unknownEnumValue: SuggestionStatus.obsolete)
  SuggestionStatus get status;
  @override
  JustificationDto get justification;
  @override
  List<SuggestionChangeDto> get changes;
  @override
  List<SuggestionAgreementDto> get agreements;
  @override
  DateTime get createdAt;
  @override
  DateTime? get resolvedAt;
  @override
  UserReferenceDto? get resolvedBy;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionDtoImplCopyWith<_$SuggestionDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SuggestionPageDto _$SuggestionPageDtoFromJson(Map<String, dynamic> json) {
  return _SuggestionPageDto.fromJson(json);
}

mixin _$SuggestionPageDto {
  List<SuggestionDto> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: GenerationStatus.active)
  GenerationStatus get generationStatus => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionPageDtoCopyWith<SuggestionPageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionPageDtoCopyWith<$Res> {
  factory $SuggestionPageDtoCopyWith(
    SuggestionPageDto value,
    $Res Function(SuggestionPageDto) then,
  ) = _$SuggestionPageDtoCopyWithImpl<$Res, SuggestionPageDto>;
  @useResult
  $Res call({
    List<SuggestionDto> items,
    String? nextCursor,
    @JsonKey(unknownEnumValue: GenerationStatus.active)
    GenerationStatus generationStatus,
  });
}

class _$SuggestionPageDtoCopyWithImpl<$Res, $Val extends SuggestionPageDto>
    implements $SuggestionPageDtoCopyWith<$Res> {
  _$SuggestionPageDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? generationStatus = null,
  }) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<SuggestionDto>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
            generationStatus: null == generationStatus
                ? _value.generationStatus
                : generationStatus as GenerationStatus,
          )
          as $Val,
    );
  }
}

abstract class _$$SuggestionPageDtoImplCopyWith<$Res>
    implements $SuggestionPageDtoCopyWith<$Res> {
  factory _$$SuggestionPageDtoImplCopyWith(
    _$SuggestionPageDtoImpl value,
    $Res Function(_$SuggestionPageDtoImpl) then,
  ) = __$$SuggestionPageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<SuggestionDto> items,
    String? nextCursor,
    @JsonKey(unknownEnumValue: GenerationStatus.active)
    GenerationStatus generationStatus,
  });
}

class __$$SuggestionPageDtoImplCopyWithImpl<$Res>
    extends _$SuggestionPageDtoCopyWithImpl<$Res, _$SuggestionPageDtoImpl>
    implements _$$SuggestionPageDtoImplCopyWith<$Res> {
  __$$SuggestionPageDtoImplCopyWithImpl(
    _$SuggestionPageDtoImpl _value,
    $Res Function(_$SuggestionPageDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? generationStatus = null,
  }) {
    return _then(
      _$SuggestionPageDtoImpl(
        items: null == items ? _value._items : items as List<SuggestionDto>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
        generationStatus: null == generationStatus
            ? _value.generationStatus
            : generationStatus as GenerationStatus,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$SuggestionPageDtoImpl extends _SuggestionPageDto {
  const _$SuggestionPageDtoImpl({
    required final List<SuggestionDto> items,
    required this.nextCursor,
    @JsonKey(unknownEnumValue: GenerationStatus.active)
    required this.generationStatus,
  }) : _items = items,
       super._();

  factory _$SuggestionPageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuggestionPageDtoImplFromJson(json);

  final List<SuggestionDto> _items;
  @override
  List<SuggestionDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  @JsonKey(unknownEnumValue: GenerationStatus.active)
  final GenerationStatus generationStatus;

  @override
  String toString() {
    return 'SuggestionPageDto(items: $items, nextCursor: $nextCursor, generationStatus: $generationStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionPageDtoImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.generationStatus, generationStatus) ||
                other.generationStatus == generationStatus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    generationStatus,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionPageDtoImplCopyWith<_$SuggestionPageDtoImpl> get copyWith =>
      __$$SuggestionPageDtoImplCopyWithImpl<_$SuggestionPageDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SuggestionPageDtoImplToJson(this);
  }
}

abstract class _SuggestionPageDto extends SuggestionPageDto {
  const factory _SuggestionPageDto({
    required final List<SuggestionDto> items,
    required final String? nextCursor,
    @JsonKey(unknownEnumValue: GenerationStatus.active)
    required final GenerationStatus generationStatus,
  }) = _$SuggestionPageDtoImpl;
  const _SuggestionPageDto._() : super._();

  factory _SuggestionPageDto.fromJson(Map<String, dynamic> json) =
      _$SuggestionPageDtoImpl.fromJson;

  @override
  List<SuggestionDto> get items;
  @override
  String? get nextCursor;
  @override
  @JsonKey(unknownEnumValue: GenerationStatus.active)
  GenerationStatus get generationStatus;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionPageDtoImplCopyWith<_$SuggestionPageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
