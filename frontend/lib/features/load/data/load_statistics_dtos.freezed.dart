part of 'load_statistics_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MemberStatisticsDto _$MemberStatisticsDtoFromJson(Map<String, dynamic> json) {
  return _MemberStatisticsDto.fromJson(json);
}

mixin _$MemberStatisticsDto {
  UserReferenceDto get member => throw _privateConstructorUsedError;
  int get completedCount => throw _privateConstructorUsedError;
  int get overdueCount => throw _privateConstructorUsedError;
  int get reassignedCount => throw _privateConstructorUsedError;
  int get unplannedCount => throw _privateConstructorUsedError;
  LoadFiguresDto get planned => throw _privateConstructorUsedError;
  LoadFiguresDto get completed => throw _privateConstructorUsedError;
  int? get capacityPercent => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberStatisticsDtoCopyWith<MemberStatisticsDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberStatisticsDtoCopyWith<$Res> {
  factory $MemberStatisticsDtoCopyWith(
    MemberStatisticsDto value,
    $Res Function(MemberStatisticsDto) then,
  ) = _$MemberStatisticsDtoCopyWithImpl<$Res, MemberStatisticsDto>;
  @useResult
  $Res call({
    UserReferenceDto member,
    int completedCount,
    int overdueCount,
    int reassignedCount,
    int unplannedCount,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
    int? capacityPercent,
  });

  $UserReferenceDtoCopyWith<$Res> get member;
  $LoadFiguresDtoCopyWith<$Res> get planned;
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class _$MemberStatisticsDtoCopyWithImpl<$Res, $Val extends MemberStatisticsDto>
    implements $MemberStatisticsDtoCopyWith<$Res> {
  _$MemberStatisticsDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? completedCount = null,
    Object? overdueCount = null,
    Object? reassignedCount = null,
    Object? unplannedCount = null,
    Object? planned = null,
    Object? completed = null,
    Object? capacityPercent = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReferenceDto,
            completedCount: null == completedCount
                ? _value.completedCount
                : completedCount as int,
            overdueCount: null == overdueCount
                ? _value.overdueCount
                : overdueCount as int,
            reassignedCount: null == reassignedCount
                ? _value.reassignedCount
                : reassignedCount as int,
            unplannedCount: null == unplannedCount
                ? _value.unplannedCount
                : unplannedCount as int,
            planned: null == planned
                ? _value.planned
                : planned as LoadFiguresDto,
            completed: null == completed
                ? _value.completed
                : completed as LoadFiguresDto,
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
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
}

abstract class _$$MemberStatisticsDtoImplCopyWith<$Res>
    implements $MemberStatisticsDtoCopyWith<$Res> {
  factory _$$MemberStatisticsDtoImplCopyWith(
    _$MemberStatisticsDtoImpl value,
    $Res Function(_$MemberStatisticsDtoImpl) then,
  ) = __$$MemberStatisticsDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReferenceDto member,
    int completedCount,
    int overdueCount,
    int reassignedCount,
    int unplannedCount,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
    int? capacityPercent,
  });

  @override
  $UserReferenceDtoCopyWith<$Res> get member;
  @override
  $LoadFiguresDtoCopyWith<$Res> get planned;
  @override
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class __$$MemberStatisticsDtoImplCopyWithImpl<$Res>
    extends _$MemberStatisticsDtoCopyWithImpl<$Res, _$MemberStatisticsDtoImpl>
    implements _$$MemberStatisticsDtoImplCopyWith<$Res> {
  __$$MemberStatisticsDtoImplCopyWithImpl(
    _$MemberStatisticsDtoImpl _value,
    $Res Function(_$MemberStatisticsDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? completedCount = null,
    Object? overdueCount = null,
    Object? reassignedCount = null,
    Object? unplannedCount = null,
    Object? planned = null,
    Object? completed = null,
    Object? capacityPercent = freezed,
  }) {
    return _then(
      _$MemberStatisticsDtoImpl(
        member: null == member ? _value.member : member as UserReferenceDto,
        completedCount: null == completedCount
            ? _value.completedCount
            : completedCount as int,
        overdueCount: null == overdueCount
            ? _value.overdueCount
            : overdueCount as int,
        reassignedCount: null == reassignedCount
            ? _value.reassignedCount
            : reassignedCount as int,
        unplannedCount: null == unplannedCount
            ? _value.unplannedCount
            : unplannedCount as int,
        planned: null == planned ? _value.planned : planned as LoadFiguresDto,
        completed: null == completed
            ? _value.completed
            : completed as LoadFiguresDto,
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$MemberStatisticsDtoImpl extends _MemberStatisticsDto {
  const _$MemberStatisticsDtoImpl({
    required this.member,
    required this.completedCount,
    required this.overdueCount,
    required this.reassignedCount,
    required this.unplannedCount,
    required this.planned,
    required this.completed,
    required this.capacityPercent,
  }) : super._();

  factory _$MemberStatisticsDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemberStatisticsDtoImplFromJson(json);

  @override
  final UserReferenceDto member;
  @override
  final int completedCount;
  @override
  final int overdueCount;
  @override
  final int reassignedCount;
  @override
  final int unplannedCount;
  @override
  final LoadFiguresDto planned;
  @override
  final LoadFiguresDto completed;
  @override
  final int? capacityPercent;

  @override
  String toString() {
    return 'MemberStatisticsDto(member: $member, completedCount: $completedCount, overdueCount: $overdueCount, reassignedCount: $reassignedCount, unplannedCount: $unplannedCount, planned: $planned, completed: $completed, capacityPercent: $capacityPercent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberStatisticsDtoImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.completedCount, completedCount) ||
                other.completedCount == completedCount) &&
            (identical(other.overdueCount, overdueCount) ||
                other.overdueCount == overdueCount) &&
            (identical(other.reassignedCount, reassignedCount) ||
                other.reassignedCount == reassignedCount) &&
            (identical(other.unplannedCount, unplannedCount) ||
                other.unplannedCount == unplannedCount) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    completedCount,
    overdueCount,
    reassignedCount,
    unplannedCount,
    planned,
    completed,
    capacityPercent,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberStatisticsDtoImplCopyWith<_$MemberStatisticsDtoImpl> get copyWith =>
      __$$MemberStatisticsDtoImplCopyWithImpl<_$MemberStatisticsDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$MemberStatisticsDtoImplToJson(this);
  }
}

abstract class _MemberStatisticsDto extends MemberStatisticsDto {
  const factory _MemberStatisticsDto({
    required final UserReferenceDto member,
    required final int completedCount,
    required final int overdueCount,
    required final int reassignedCount,
    required final int unplannedCount,
    required final LoadFiguresDto planned,
    required final LoadFiguresDto completed,
    required final int? capacityPercent,
  }) = _$MemberStatisticsDtoImpl;
  const _MemberStatisticsDto._() : super._();

  factory _MemberStatisticsDto.fromJson(Map<String, dynamic> json) =
      _$MemberStatisticsDtoImpl.fromJson;

  @override
  UserReferenceDto get member;
  @override
  int get completedCount;
  @override
  int get overdueCount;
  @override
  int get reassignedCount;
  @override
  int get unplannedCount;
  @override
  LoadFiguresDto get planned;
  @override
  LoadFiguresDto get completed;
  @override
  int? get capacityPercent;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberStatisticsDtoImplCopyWith<_$MemberStatisticsDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

StatisticsPointDto _$StatisticsPointDtoFromJson(Map<String, dynamic> json) {
  return _StatisticsPointDto.fromJson(json);
}

mixin _$StatisticsPointDto {
  DateRangeDto get range => throw _privateConstructorUsedError;
  List<MemberStatisticsDto> get members => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $StatisticsPointDtoCopyWith<StatisticsPointDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $StatisticsPointDtoCopyWith<$Res> {
  factory $StatisticsPointDtoCopyWith(
    StatisticsPointDto value,
    $Res Function(StatisticsPointDto) then,
  ) = _$StatisticsPointDtoCopyWithImpl<$Res, StatisticsPointDto>;
  @useResult
  $Res call({DateRangeDto range, List<MemberStatisticsDto> members});

  $DateRangeDtoCopyWith<$Res> get range;
}

class _$StatisticsPointDtoCopyWithImpl<$Res, $Val extends StatisticsPointDto>
    implements $StatisticsPointDtoCopyWith<$Res> {
  _$StatisticsPointDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? range = null, Object? members = null}) {
    return _then(
      _value.copyWith(
            range: null == range ? _value.range : range as DateRangeDto,
            members: null == members
                ? _value.members
                : members as List<MemberStatisticsDto>,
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

abstract class _$$StatisticsPointDtoImplCopyWith<$Res>
    implements $StatisticsPointDtoCopyWith<$Res> {
  factory _$$StatisticsPointDtoImplCopyWith(
    _$StatisticsPointDtoImpl value,
    $Res Function(_$StatisticsPointDtoImpl) then,
  ) = __$$StatisticsPointDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateRangeDto range, List<MemberStatisticsDto> members});

  @override
  $DateRangeDtoCopyWith<$Res> get range;
}

class __$$StatisticsPointDtoImplCopyWithImpl<$Res>
    extends _$StatisticsPointDtoCopyWithImpl<$Res, _$StatisticsPointDtoImpl>
    implements _$$StatisticsPointDtoImplCopyWith<$Res> {
  __$$StatisticsPointDtoImplCopyWithImpl(
    _$StatisticsPointDtoImpl _value,
    $Res Function(_$StatisticsPointDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? range = null, Object? members = null}) {
    return _then(
      _$StatisticsPointDtoImpl(
        range: null == range ? _value.range : range as DateRangeDto,
        members: null == members
            ? _value._members
            : members as List<MemberStatisticsDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$StatisticsPointDtoImpl extends _StatisticsPointDto {
  const _$StatisticsPointDtoImpl({
    required this.range,
    required final List<MemberStatisticsDto> members,
  }) : _members = members,
       super._();

  factory _$StatisticsPointDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$StatisticsPointDtoImplFromJson(json);

  @override
  final DateRangeDto range;
  final List<MemberStatisticsDto> _members;
  @override
  List<MemberStatisticsDto> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  @override
  String toString() {
    return 'StatisticsPointDto(range: $range, members: $members)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StatisticsPointDtoImpl &&
            (identical(other.range, range) || other.range == range) &&
            const DeepCollectionEquality().equals(other._members, _members));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    range,
    const DeepCollectionEquality().hash(_members),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StatisticsPointDtoImplCopyWith<_$StatisticsPointDtoImpl> get copyWith =>
      __$$StatisticsPointDtoImplCopyWithImpl<_$StatisticsPointDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$StatisticsPointDtoImplToJson(this);
  }
}

abstract class _StatisticsPointDto extends StatisticsPointDto {
  const factory _StatisticsPointDto({
    required final DateRangeDto range,
    required final List<MemberStatisticsDto> members,
  }) = _$StatisticsPointDtoImpl;
  const _StatisticsPointDto._() : super._();

  factory _StatisticsPointDto.fromJson(Map<String, dynamic> json) =
      _$StatisticsPointDtoImpl.fromJson;

  @override
  DateRangeDto get range;
  @override
  List<MemberStatisticsDto> get members;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StatisticsPointDtoImplCopyWith<_$StatisticsPointDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LoadStatisticsDto _$LoadStatisticsDtoFromJson(Map<String, dynamic> json) {
  return _LoadStatisticsDto.fromJson(json);
}

mixin _$LoadStatisticsDto {
  DateRangeDto get range => throw _privateConstructorUsedError;
  List<MemberStatisticsDto> get members => throw _privateConstructorUsedError;
  List<StatisticsPointDto> get series => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadStatisticsDtoCopyWith<LoadStatisticsDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadStatisticsDtoCopyWith<$Res> {
  factory $LoadStatisticsDtoCopyWith(
    LoadStatisticsDto value,
    $Res Function(LoadStatisticsDto) then,
  ) = _$LoadStatisticsDtoCopyWithImpl<$Res, LoadStatisticsDto>;
  @useResult
  $Res call({
    DateRangeDto range,
    List<MemberStatisticsDto> members,
    List<StatisticsPointDto> series,
  });

  $DateRangeDtoCopyWith<$Res> get range;
}

class _$LoadStatisticsDtoCopyWithImpl<$Res, $Val extends LoadStatisticsDto>
    implements $LoadStatisticsDtoCopyWith<$Res> {
  _$LoadStatisticsDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? range = null,
    Object? members = null,
    Object? series = null,
  }) {
    return _then(
      _value.copyWith(
            range: null == range ? _value.range : range as DateRangeDto,
            members: null == members
                ? _value.members
                : members as List<MemberStatisticsDto>,
            series: null == series
                ? _value.series
                : series as List<StatisticsPointDto>,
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

abstract class _$$LoadStatisticsDtoImplCopyWith<$Res>
    implements $LoadStatisticsDtoCopyWith<$Res> {
  factory _$$LoadStatisticsDtoImplCopyWith(
    _$LoadStatisticsDtoImpl value,
    $Res Function(_$LoadStatisticsDtoImpl) then,
  ) = __$$LoadStatisticsDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    DateRangeDto range,
    List<MemberStatisticsDto> members,
    List<StatisticsPointDto> series,
  });

  @override
  $DateRangeDtoCopyWith<$Res> get range;
}

class __$$LoadStatisticsDtoImplCopyWithImpl<$Res>
    extends _$LoadStatisticsDtoCopyWithImpl<$Res, _$LoadStatisticsDtoImpl>
    implements _$$LoadStatisticsDtoImplCopyWith<$Res> {
  __$$LoadStatisticsDtoImplCopyWithImpl(
    _$LoadStatisticsDtoImpl _value,
    $Res Function(_$LoadStatisticsDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? range = null,
    Object? members = null,
    Object? series = null,
  }) {
    return _then(
      _$LoadStatisticsDtoImpl(
        range: null == range ? _value.range : range as DateRangeDto,
        members: null == members
            ? _value._members
            : members as List<MemberStatisticsDto>,
        series: null == series
            ? _value._series
            : series as List<StatisticsPointDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadStatisticsDtoImpl extends _LoadStatisticsDto {
  const _$LoadStatisticsDtoImpl({
    required this.range,
    required final List<MemberStatisticsDto> members,
    required final List<StatisticsPointDto> series,
  }) : _members = members,
       _series = series,
       super._();

  factory _$LoadStatisticsDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadStatisticsDtoImplFromJson(json);

  @override
  final DateRangeDto range;
  final List<MemberStatisticsDto> _members;
  @override
  List<MemberStatisticsDto> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  final List<StatisticsPointDto> _series;
  @override
  List<StatisticsPointDto> get series {
    if (_series is EqualUnmodifiableListView) return _series;
    return EqualUnmodifiableListView(_series);
  }

  @override
  String toString() {
    return 'LoadStatisticsDto(range: $range, members: $members, series: $series)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadStatisticsDtoImpl &&
            (identical(other.range, range) || other.range == range) &&
            const DeepCollectionEquality().equals(other._members, _members) &&
            const DeepCollectionEquality().equals(other._series, _series));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    range,
    const DeepCollectionEquality().hash(_members),
    const DeepCollectionEquality().hash(_series),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadStatisticsDtoImplCopyWith<_$LoadStatisticsDtoImpl> get copyWith =>
      __$$LoadStatisticsDtoImplCopyWithImpl<_$LoadStatisticsDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadStatisticsDtoImplToJson(this);
  }
}

abstract class _LoadStatisticsDto extends LoadStatisticsDto {
  const factory _LoadStatisticsDto({
    required final DateRangeDto range,
    required final List<MemberStatisticsDto> members,
    required final List<StatisticsPointDto> series,
  }) = _$LoadStatisticsDtoImpl;
  const _LoadStatisticsDto._() : super._();

  factory _LoadStatisticsDto.fromJson(Map<String, dynamic> json) =
      _$LoadStatisticsDtoImpl.fromJson;

  @override
  DateRangeDto get range;
  @override
  List<MemberStatisticsDto> get members;
  @override
  List<StatisticsPointDto> get series;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadStatisticsDtoImplCopyWith<_$LoadStatisticsDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
