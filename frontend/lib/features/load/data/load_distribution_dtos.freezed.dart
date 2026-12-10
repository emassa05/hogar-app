part of 'load_distribution_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MemberLoadDto _$MemberLoadDtoFromJson(Map<String, dynamic> json) {
  return _MemberLoadDto.fromJson(json);
}

mixin _$MemberLoadDto {
  UserReferenceDto get member => throw _privateConstructorUsedError;
  int? get capacityPercent => throw _privateConstructorUsedError;
  LoadFiguresDto get planned => throw _privateConstructorUsedError;
  LoadFiguresDto get completed => throw _privateConstructorUsedError;
  LoadFiguresDto get previousPlanned => throw _privateConstructorUsedError;
  LoadFiguresDto get previousCompleted => throw _privateConstructorUsedError;
  double? get plannedSharePercent => throw _privateConstructorUsedError;
  double? get completedSharePercent => throw _privateConstructorUsedError;
  double? get deviationPoints => throw _privateConstructorUsedError;
  bool? get isImbalanced => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberLoadDtoCopyWith<MemberLoadDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberLoadDtoCopyWith<$Res> {
  factory $MemberLoadDtoCopyWith(
    MemberLoadDto value,
    $Res Function(MemberLoadDto) then,
  ) = _$MemberLoadDtoCopyWithImpl<$Res, MemberLoadDto>;
  @useResult
  $Res call({
    UserReferenceDto member,
    int? capacityPercent,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
    LoadFiguresDto previousPlanned,
    LoadFiguresDto previousCompleted,
    double? plannedSharePercent,
    double? completedSharePercent,
    double? deviationPoints,
    bool? isImbalanced,
  });

  $UserReferenceDtoCopyWith<$Res> get member;
  $LoadFiguresDtoCopyWith<$Res> get planned;
  $LoadFiguresDtoCopyWith<$Res> get completed;
  $LoadFiguresDtoCopyWith<$Res> get previousPlanned;
  $LoadFiguresDtoCopyWith<$Res> get previousCompleted;
}

class _$MemberLoadDtoCopyWithImpl<$Res, $Val extends MemberLoadDto>
    implements $MemberLoadDtoCopyWith<$Res> {
  _$MemberLoadDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? previousPlanned = null,
    Object? previousCompleted = null,
    Object? plannedSharePercent = freezed,
    Object? completedSharePercent = freezed,
    Object? deviationPoints = freezed,
    Object? isImbalanced = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReferenceDto,
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
            planned: null == planned
                ? _value.planned
                : planned as LoadFiguresDto,
            completed: null == completed
                ? _value.completed
                : completed as LoadFiguresDto,
            previousPlanned: null == previousPlanned
                ? _value.previousPlanned
                : previousPlanned as LoadFiguresDto,
            previousCompleted: null == previousCompleted
                ? _value.previousCompleted
                : previousCompleted as LoadFiguresDto,
            plannedSharePercent: freezed == plannedSharePercent
                ? _value.plannedSharePercent
                : plannedSharePercent as double?,
            completedSharePercent: freezed == completedSharePercent
                ? _value.completedSharePercent
                : completedSharePercent as double?,
            deviationPoints: freezed == deviationPoints
                ? _value.deviationPoints
                : deviationPoints as double?,
            isImbalanced: freezed == isImbalanced
                ? _value.isImbalanced
                : isImbalanced as bool?,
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

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get planned {
    return $LoadFiguresDtoCopyWith<$Res>(_value.planned, (value) {
      return _then(_value.copyWith(planned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get completed {
    return $LoadFiguresDtoCopyWith<$Res>(_value.completed, (value) {
      return _then(_value.copyWith(completed: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get previousPlanned {
    return $LoadFiguresDtoCopyWith<$Res>(_value.previousPlanned, (value) {
      return _then(_value.copyWith(previousPlanned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get previousCompleted {
    return $LoadFiguresDtoCopyWith<$Res>(_value.previousCompleted, (value) {
      return _then(_value.copyWith(previousCompleted: value) as $Val);
    });
  }
}

abstract class _$$MemberLoadDtoImplCopyWith<$Res>
    implements $MemberLoadDtoCopyWith<$Res> {
  factory _$$MemberLoadDtoImplCopyWith(
    _$MemberLoadDtoImpl value,
    $Res Function(_$MemberLoadDtoImpl) then,
  ) = __$$MemberLoadDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReferenceDto member,
    int? capacityPercent,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
    LoadFiguresDto previousPlanned,
    LoadFiguresDto previousCompleted,
    double? plannedSharePercent,
    double? completedSharePercent,
    double? deviationPoints,
    bool? isImbalanced,
  });

  @override
  $UserReferenceDtoCopyWith<$Res> get member;
  @override
  $LoadFiguresDtoCopyWith<$Res> get planned;
  @override
  $LoadFiguresDtoCopyWith<$Res> get completed;
  @override
  $LoadFiguresDtoCopyWith<$Res> get previousPlanned;
  @override
  $LoadFiguresDtoCopyWith<$Res> get previousCompleted;
}

class __$$MemberLoadDtoImplCopyWithImpl<$Res>
    extends _$MemberLoadDtoCopyWithImpl<$Res, _$MemberLoadDtoImpl>
    implements _$$MemberLoadDtoImplCopyWith<$Res> {
  __$$MemberLoadDtoImplCopyWithImpl(
    _$MemberLoadDtoImpl _value,
    $Res Function(_$MemberLoadDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? previousPlanned = null,
    Object? previousCompleted = null,
    Object? plannedSharePercent = freezed,
    Object? completedSharePercent = freezed,
    Object? deviationPoints = freezed,
    Object? isImbalanced = freezed,
  }) {
    return _then(
      _$MemberLoadDtoImpl(
        member: null == member ? _value.member : member as UserReferenceDto,
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
        planned: null == planned ? _value.planned : planned as LoadFiguresDto,
        completed: null == completed
            ? _value.completed
            : completed as LoadFiguresDto,
        previousPlanned: null == previousPlanned
            ? _value.previousPlanned
            : previousPlanned as LoadFiguresDto,
        previousCompleted: null == previousCompleted
            ? _value.previousCompleted
            : previousCompleted as LoadFiguresDto,
        plannedSharePercent: freezed == plannedSharePercent
            ? _value.plannedSharePercent
            : plannedSharePercent as double?,
        completedSharePercent: freezed == completedSharePercent
            ? _value.completedSharePercent
            : completedSharePercent as double?,
        deviationPoints: freezed == deviationPoints
            ? _value.deviationPoints
            : deviationPoints as double?,
        isImbalanced: freezed == isImbalanced
            ? _value.isImbalanced
            : isImbalanced as bool?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$MemberLoadDtoImpl extends _MemberLoadDto {
  const _$MemberLoadDtoImpl({
    required this.member,
    required this.capacityPercent,
    required this.planned,
    required this.completed,
    required this.previousPlanned,
    required this.previousCompleted,
    required this.plannedSharePercent,
    required this.completedSharePercent,
    required this.deviationPoints,
    required this.isImbalanced,
  }) : super._();

  factory _$MemberLoadDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemberLoadDtoImplFromJson(json);

  @override
  final UserReferenceDto member;
  @override
  final int? capacityPercent;
  @override
  final LoadFiguresDto planned;
  @override
  final LoadFiguresDto completed;
  @override
  final LoadFiguresDto previousPlanned;
  @override
  final LoadFiguresDto previousCompleted;
  @override
  final double? plannedSharePercent;
  @override
  final double? completedSharePercent;
  @override
  final double? deviationPoints;
  @override
  final bool? isImbalanced;

  @override
  String toString() {
    return 'MemberLoadDto(member: $member, capacityPercent: $capacityPercent, planned: $planned, completed: $completed, previousPlanned: $previousPlanned, previousCompleted: $previousCompleted, plannedSharePercent: $plannedSharePercent, completedSharePercent: $completedSharePercent, deviationPoints: $deviationPoints, isImbalanced: $isImbalanced)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberLoadDtoImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            (identical(other.previousPlanned, previousPlanned) ||
                other.previousPlanned == previousPlanned) &&
            (identical(other.previousCompleted, previousCompleted) ||
                other.previousCompleted == previousCompleted) &&
            (identical(other.plannedSharePercent, plannedSharePercent) ||
                other.plannedSharePercent == plannedSharePercent) &&
            (identical(other.completedSharePercent, completedSharePercent) ||
                other.completedSharePercent == completedSharePercent) &&
            (identical(other.deviationPoints, deviationPoints) ||
                other.deviationPoints == deviationPoints) &&
            (identical(other.isImbalanced, isImbalanced) ||
                other.isImbalanced == isImbalanced));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    capacityPercent,
    planned,
    completed,
    previousPlanned,
    previousCompleted,
    plannedSharePercent,
    completedSharePercent,
    deviationPoints,
    isImbalanced,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberLoadDtoImplCopyWith<_$MemberLoadDtoImpl> get copyWith =>
      __$$MemberLoadDtoImplCopyWithImpl<_$MemberLoadDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MemberLoadDtoImplToJson(this);
  }
}

abstract class _MemberLoadDto extends MemberLoadDto {
  const factory _MemberLoadDto({
    required final UserReferenceDto member,
    required final int? capacityPercent,
    required final LoadFiguresDto planned,
    required final LoadFiguresDto completed,
    required final LoadFiguresDto previousPlanned,
    required final LoadFiguresDto previousCompleted,
    required final double? plannedSharePercent,
    required final double? completedSharePercent,
    required final double? deviationPoints,
    required final bool? isImbalanced,
  }) = _$MemberLoadDtoImpl;
  const _MemberLoadDto._() : super._();

  factory _MemberLoadDto.fromJson(Map<String, dynamic> json) =
      _$MemberLoadDtoImpl.fromJson;

  @override
  UserReferenceDto get member;
  @override
  int? get capacityPercent;
  @override
  LoadFiguresDto get planned;
  @override
  LoadFiguresDto get completed;
  @override
  LoadFiguresDto get previousPlanned;
  @override
  LoadFiguresDto get previousCompleted;
  @override
  double? get plannedSharePercent;
  @override
  double? get completedSharePercent;
  @override
  double? get deviationPoints;
  @override
  bool? get isImbalanced;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberLoadDtoImplCopyWith<_$MemberLoadDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LoadPeriodDto _$LoadPeriodDtoFromJson(Map<String, dynamic> json) {
  return _LoadPeriodDto.fromJson(json);
}

mixin _$LoadPeriodDto {
  LoadPeriod get granularity => throw _privateConstructorUsedError;
  DateRangeDto get range => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadPeriodDtoCopyWith<LoadPeriodDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadPeriodDtoCopyWith<$Res> {
  factory $LoadPeriodDtoCopyWith(
    LoadPeriodDto value,
    $Res Function(LoadPeriodDto) then,
  ) = _$LoadPeriodDtoCopyWithImpl<$Res, LoadPeriodDto>;
  @useResult
  $Res call({LoadPeriod granularity, DateRangeDto range});

  $DateRangeDtoCopyWith<$Res> get range;
}

class _$LoadPeriodDtoCopyWithImpl<$Res, $Val extends LoadPeriodDto>
    implements $LoadPeriodDtoCopyWith<$Res> {
  _$LoadPeriodDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? granularity = null, Object? range = null}) {
    return _then(
      _value.copyWith(
            granularity: null == granularity
                ? _value.granularity
                : granularity as LoadPeriod,
            range: null == range ? _value.range : range as DateRangeDto,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $DateRangeDtoCopyWith<$Res> get range {
    return $DateRangeDtoCopyWith<$Res>(_value.range, (value) {
      return _then(_value.copyWith(range: value) as $Val);
    });
  }
}

abstract class _$$LoadPeriodDtoImplCopyWith<$Res>
    implements $LoadPeriodDtoCopyWith<$Res> {
  factory _$$LoadPeriodDtoImplCopyWith(
    _$LoadPeriodDtoImpl value,
    $Res Function(_$LoadPeriodDtoImpl) then,
  ) = __$$LoadPeriodDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({LoadPeriod granularity, DateRangeDto range});

  @override
  $DateRangeDtoCopyWith<$Res> get range;
}

class __$$LoadPeriodDtoImplCopyWithImpl<$Res>
    extends _$LoadPeriodDtoCopyWithImpl<$Res, _$LoadPeriodDtoImpl>
    implements _$$LoadPeriodDtoImplCopyWith<$Res> {
  __$$LoadPeriodDtoImplCopyWithImpl(
    _$LoadPeriodDtoImpl _value,
    $Res Function(_$LoadPeriodDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? granularity = null, Object? range = null}) {
    return _then(
      _$LoadPeriodDtoImpl(
        granularity: null == granularity
            ? _value.granularity
            : granularity as LoadPeriod,
        range: null == range ? _value.range : range as DateRangeDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadPeriodDtoImpl implements _LoadPeriodDto {
  const _$LoadPeriodDtoImpl({required this.granularity, required this.range});

  factory _$LoadPeriodDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadPeriodDtoImplFromJson(json);

  @override
  final LoadPeriod granularity;
  @override
  final DateRangeDto range;

  @override
  String toString() {
    return 'LoadPeriodDto(granularity: $granularity, range: $range)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadPeriodDtoImpl &&
            (identical(other.granularity, granularity) ||
                other.granularity == granularity) &&
            (identical(other.range, range) || other.range == range));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, granularity, range);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadPeriodDtoImplCopyWith<_$LoadPeriodDtoImpl> get copyWith =>
      __$$LoadPeriodDtoImplCopyWithImpl<_$LoadPeriodDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadPeriodDtoImplToJson(this);
  }
}

abstract class _LoadPeriodDto implements LoadPeriodDto {
  const factory _LoadPeriodDto({
    required final LoadPeriod granularity,
    required final DateRangeDto range,
  }) = _$LoadPeriodDtoImpl;

  factory _LoadPeriodDto.fromJson(Map<String, dynamic> json) =
      _$LoadPeriodDtoImpl.fromJson;

  @override
  LoadPeriod get granularity;
  @override
  DateRangeDto get range;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadPeriodDtoImplCopyWith<_$LoadPeriodDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LoadTotalsDto _$LoadTotalsDtoFromJson(Map<String, dynamic> json) {
  return _LoadTotalsDto.fromJson(json);
}

mixin _$LoadTotalsDto {
  LoadFiguresDto get planned => throw _privateConstructorUsedError;
  LoadFiguresDto get completed => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadTotalsDtoCopyWith<LoadTotalsDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadTotalsDtoCopyWith<$Res> {
  factory $LoadTotalsDtoCopyWith(
    LoadTotalsDto value,
    $Res Function(LoadTotalsDto) then,
  ) = _$LoadTotalsDtoCopyWithImpl<$Res, LoadTotalsDto>;
  @useResult
  $Res call({LoadFiguresDto planned, LoadFiguresDto completed});

  $LoadFiguresDtoCopyWith<$Res> get planned;
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class _$LoadTotalsDtoCopyWithImpl<$Res, $Val extends LoadTotalsDto>
    implements $LoadTotalsDtoCopyWith<$Res> {
  _$LoadTotalsDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? planned = null, Object? completed = null}) {
    return _then(
      _value.copyWith(
            planned: null == planned
                ? _value.planned
                : planned as LoadFiguresDto,
            completed: null == completed
                ? _value.completed
                : completed as LoadFiguresDto,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get planned {
    return $LoadFiguresDtoCopyWith<$Res>(_value.planned, (value) {
      return _then(_value.copyWith(planned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresDtoCopyWith<$Res> get completed {
    return $LoadFiguresDtoCopyWith<$Res>(_value.completed, (value) {
      return _then(_value.copyWith(completed: value) as $Val);
    });
  }
}

abstract class _$$LoadTotalsDtoImplCopyWith<$Res>
    implements $LoadTotalsDtoCopyWith<$Res> {
  factory _$$LoadTotalsDtoImplCopyWith(
    _$LoadTotalsDtoImpl value,
    $Res Function(_$LoadTotalsDtoImpl) then,
  ) = __$$LoadTotalsDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({LoadFiguresDto planned, LoadFiguresDto completed});

  @override
  $LoadFiguresDtoCopyWith<$Res> get planned;
  @override
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class __$$LoadTotalsDtoImplCopyWithImpl<$Res>
    extends _$LoadTotalsDtoCopyWithImpl<$Res, _$LoadTotalsDtoImpl>
    implements _$$LoadTotalsDtoImplCopyWith<$Res> {
  __$$LoadTotalsDtoImplCopyWithImpl(
    _$LoadTotalsDtoImpl _value,
    $Res Function(_$LoadTotalsDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? planned = null, Object? completed = null}) {
    return _then(
      _$LoadTotalsDtoImpl(
        planned: null == planned ? _value.planned : planned as LoadFiguresDto,
        completed: null == completed
            ? _value.completed
            : completed as LoadFiguresDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadTotalsDtoImpl implements _LoadTotalsDto {
  const _$LoadTotalsDtoImpl({required this.planned, required this.completed});

  factory _$LoadTotalsDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadTotalsDtoImplFromJson(json);

  @override
  final LoadFiguresDto planned;
  @override
  final LoadFiguresDto completed;

  @override
  String toString() {
    return 'LoadTotalsDto(planned: $planned, completed: $completed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadTotalsDtoImpl &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, planned, completed);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadTotalsDtoImplCopyWith<_$LoadTotalsDtoImpl> get copyWith =>
      __$$LoadTotalsDtoImplCopyWithImpl<_$LoadTotalsDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadTotalsDtoImplToJson(this);
  }
}

abstract class _LoadTotalsDto implements LoadTotalsDto {
  const factory _LoadTotalsDto({
    required final LoadFiguresDto planned,
    required final LoadFiguresDto completed,
  }) = _$LoadTotalsDtoImpl;

  factory _LoadTotalsDto.fromJson(Map<String, dynamic> json) =
      _$LoadTotalsDtoImpl.fromJson;

  @override
  LoadFiguresDto get planned;
  @override
  LoadFiguresDto get completed;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadTotalsDtoImplCopyWith<_$LoadTotalsDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LoadDistributionDto _$LoadDistributionDtoFromJson(Map<String, dynamic> json) {
  return _LoadDistributionDto.fromJson(json);
}

mixin _$LoadDistributionDto {
  LoadPeriodDto get period => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
  CapacityStatus get capacityStatus => throw _privateConstructorUsedError;
  int? get imbalanceThresholdPercent => throw _privateConstructorUsedError;
  List<MemberLoadDto> get members => throw _privateConstructorUsedError;
  LoadTotalsDto get totals => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadDistributionDtoCopyWith<LoadDistributionDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadDistributionDtoCopyWith<$Res> {
  factory $LoadDistributionDtoCopyWith(
    LoadDistributionDto value,
    $Res Function(LoadDistributionDto) then,
  ) = _$LoadDistributionDtoCopyWithImpl<$Res, LoadDistributionDto>;
  @useResult
  $Res call({
    LoadPeriodDto period,
    @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
    CapacityStatus capacityStatus,
    int? imbalanceThresholdPercent,
    List<MemberLoadDto> members,
    LoadTotalsDto totals,
  });

  $LoadPeriodDtoCopyWith<$Res> get period;
  $LoadTotalsDtoCopyWith<$Res> get totals;
}

class _$LoadDistributionDtoCopyWithImpl<$Res, $Val extends LoadDistributionDto>
    implements $LoadDistributionDtoCopyWith<$Res> {
  _$LoadDistributionDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? capacityStatus = null,
    Object? imbalanceThresholdPercent = freezed,
    Object? members = null,
    Object? totals = null,
  }) {
    return _then(
      _value.copyWith(
            period: null == period ? _value.period : period as LoadPeriodDto,
            capacityStatus: null == capacityStatus
                ? _value.capacityStatus
                : capacityStatus as CapacityStatus,
            imbalanceThresholdPercent: freezed == imbalanceThresholdPercent
                ? _value.imbalanceThresholdPercent
                : imbalanceThresholdPercent as int?,
            members: null == members
                ? _value.members
                : members as List<MemberLoadDto>,
            totals: null == totals ? _value.totals : totals as LoadTotalsDto,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadPeriodDtoCopyWith<$Res> get period {
    return $LoadPeriodDtoCopyWith<$Res>(_value.period, (value) {
      return _then(_value.copyWith(period: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadTotalsDtoCopyWith<$Res> get totals {
    return $LoadTotalsDtoCopyWith<$Res>(_value.totals, (value) {
      return _then(_value.copyWith(totals: value) as $Val);
    });
  }
}

abstract class _$$LoadDistributionDtoImplCopyWith<$Res>
    implements $LoadDistributionDtoCopyWith<$Res> {
  factory _$$LoadDistributionDtoImplCopyWith(
    _$LoadDistributionDtoImpl value,
    $Res Function(_$LoadDistributionDtoImpl) then,
  ) = __$$LoadDistributionDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    LoadPeriodDto period,
    @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
    CapacityStatus capacityStatus,
    int? imbalanceThresholdPercent,
    List<MemberLoadDto> members,
    LoadTotalsDto totals,
  });

  @override
  $LoadPeriodDtoCopyWith<$Res> get period;
  @override
  $LoadTotalsDtoCopyWith<$Res> get totals;
}

class __$$LoadDistributionDtoImplCopyWithImpl<$Res>
    extends _$LoadDistributionDtoCopyWithImpl<$Res, _$LoadDistributionDtoImpl>
    implements _$$LoadDistributionDtoImplCopyWith<$Res> {
  __$$LoadDistributionDtoImplCopyWithImpl(
    _$LoadDistributionDtoImpl _value,
    $Res Function(_$LoadDistributionDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? capacityStatus = null,
    Object? imbalanceThresholdPercent = freezed,
    Object? members = null,
    Object? totals = null,
  }) {
    return _then(
      _$LoadDistributionDtoImpl(
        period: null == period ? _value.period : period as LoadPeriodDto,
        capacityStatus: null == capacityStatus
            ? _value.capacityStatus
            : capacityStatus as CapacityStatus,
        imbalanceThresholdPercent: freezed == imbalanceThresholdPercent
            ? _value.imbalanceThresholdPercent
            : imbalanceThresholdPercent as int?,
        members: null == members
            ? _value._members
            : members as List<MemberLoadDto>,
        totals: null == totals ? _value.totals : totals as LoadTotalsDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadDistributionDtoImpl extends _LoadDistributionDto {
  const _$LoadDistributionDtoImpl({
    required this.period,
    @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
    required this.capacityStatus,
    required this.imbalanceThresholdPercent,
    required final List<MemberLoadDto> members,
    required this.totals,
  }) : _members = members,
       super._();

  factory _$LoadDistributionDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadDistributionDtoImplFromJson(json);

  @override
  final LoadPeriodDto period;
  @override
  @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
  final CapacityStatus capacityStatus;
  @override
  final int? imbalanceThresholdPercent;
  final List<MemberLoadDto> _members;
  @override
  List<MemberLoadDto> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  @override
  final LoadTotalsDto totals;

  @override
  String toString() {
    return 'LoadDistributionDto(period: $period, capacityStatus: $capacityStatus, imbalanceThresholdPercent: $imbalanceThresholdPercent, members: $members, totals: $totals)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadDistributionDtoImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.capacityStatus, capacityStatus) ||
                other.capacityStatus == capacityStatus) &&
            (identical(
                  other.imbalanceThresholdPercent,
                  imbalanceThresholdPercent,
                ) ||
                other.imbalanceThresholdPercent == imbalanceThresholdPercent) &&
            const DeepCollectionEquality().equals(other._members, _members) &&
            (identical(other.totals, totals) || other.totals == totals));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    period,
    capacityStatus,
    imbalanceThresholdPercent,
    const DeepCollectionEquality().hash(_members),
    totals,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadDistributionDtoImplCopyWith<_$LoadDistributionDtoImpl> get copyWith =>
      __$$LoadDistributionDtoImplCopyWithImpl<_$LoadDistributionDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadDistributionDtoImplToJson(this);
  }
}

abstract class _LoadDistributionDto extends LoadDistributionDto {
  const factory _LoadDistributionDto({
    required final LoadPeriodDto period,
    @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
    required final CapacityStatus capacityStatus,
    required final int? imbalanceThresholdPercent,
    required final List<MemberLoadDto> members,
    required final LoadTotalsDto totals,
  }) = _$LoadDistributionDtoImpl;
  const _LoadDistributionDto._() : super._();

  factory _LoadDistributionDto.fromJson(Map<String, dynamic> json) =
      _$LoadDistributionDtoImpl.fromJson;

  @override
  LoadPeriodDto get period;
  @override
  @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
  CapacityStatus get capacityStatus;
  @override
  int? get imbalanceThresholdPercent;
  @override
  List<MemberLoadDto> get members;
  @override
  LoadTotalsDto get totals;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadDistributionDtoImplCopyWith<_$LoadDistributionDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
