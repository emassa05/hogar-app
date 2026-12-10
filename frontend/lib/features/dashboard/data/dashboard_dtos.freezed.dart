part of 'dashboard_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

DashboardParticipationDto _$DashboardParticipationDtoFromJson(
  Map<String, dynamic> json,
) {
  return _DashboardParticipationDto.fromJson(json);
}

mixin _$DashboardParticipationDto {
  String get id => throw _privateConstructorUsedError;
  UserReferenceDto? get assignee => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardParticipationDtoCopyWith<DashboardParticipationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardParticipationDtoCopyWith<$Res> {
  factory $DashboardParticipationDtoCopyWith(
    DashboardParticipationDto value,
    $Res Function(DashboardParticipationDto) then,
  ) = _$DashboardParticipationDtoCopyWithImpl<$Res, DashboardParticipationDto>;
  @useResult
  $Res call({String id, UserReferenceDto? assignee, TaskStatus status});

  $UserReferenceDtoCopyWith<$Res>? get assignee;
}

class _$DashboardParticipationDtoCopyWithImpl<
  $Res,
  $Val extends DashboardParticipationDto
>
    implements $DashboardParticipationDtoCopyWith<$Res> {
  _$DashboardParticipationDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? assignee = freezed,
    Object? status = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            assignee: freezed == assignee
                ? _value.assignee
                : assignee as UserReferenceDto?,
            status: null == status ? _value.status : status as TaskStatus,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res>? get assignee {
    if (_value.assignee == null) {
      return null;
    }

    return $UserReferenceDtoCopyWith<$Res>(_value.assignee!, (value) {
      return _then(_value.copyWith(assignee: value) as $Val);
    });
  }
}

abstract class _$$DashboardParticipationDtoImplCopyWith<$Res>
    implements $DashboardParticipationDtoCopyWith<$Res> {
  factory _$$DashboardParticipationDtoImplCopyWith(
    _$DashboardParticipationDtoImpl value,
    $Res Function(_$DashboardParticipationDtoImpl) then,
  ) = __$$DashboardParticipationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, UserReferenceDto? assignee, TaskStatus status});

  @override
  $UserReferenceDtoCopyWith<$Res>? get assignee;
}

class __$$DashboardParticipationDtoImplCopyWithImpl<$Res>
    extends
        _$DashboardParticipationDtoCopyWithImpl<
          $Res,
          _$DashboardParticipationDtoImpl
        >
    implements _$$DashboardParticipationDtoImplCopyWith<$Res> {
  __$$DashboardParticipationDtoImplCopyWithImpl(
    _$DashboardParticipationDtoImpl _value,
    $Res Function(_$DashboardParticipationDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? assignee = freezed,
    Object? status = null,
  }) {
    return _then(
      _$DashboardParticipationDtoImpl(
        id: null == id ? _value.id : id as String,
        assignee: freezed == assignee
            ? _value.assignee
            : assignee as UserReferenceDto?,
        status: null == status ? _value.status : status as TaskStatus,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$DashboardParticipationDtoImpl extends _DashboardParticipationDto {
  const _$DashboardParticipationDtoImpl({
    required this.id,
    required this.assignee,
    required this.status,
  }) : super._();

  factory _$DashboardParticipationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardParticipationDtoImplFromJson(json);

  @override
  final String id;
  @override
  final UserReferenceDto? assignee;
  @override
  final TaskStatus status;

  @override
  String toString() {
    return 'DashboardParticipationDto(id: $id, assignee: $assignee, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardParticipationDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.assignee, assignee) ||
                other.assignee == assignee) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, assignee, status);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardParticipationDtoImplCopyWith<_$DashboardParticipationDtoImpl>
  get copyWith =>
      __$$DashboardParticipationDtoImplCopyWithImpl<
        _$DashboardParticipationDtoImpl
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardParticipationDtoImplToJson(this);
  }
}

abstract class _DashboardParticipationDto extends DashboardParticipationDto {
  const factory _DashboardParticipationDto({
    required final String id,
    required final UserReferenceDto? assignee,
    required final TaskStatus status,
  }) = _$DashboardParticipationDtoImpl;
  const _DashboardParticipationDto._() : super._();

  factory _DashboardParticipationDto.fromJson(Map<String, dynamic> json) =
      _$DashboardParticipationDtoImpl.fromJson;

  @override
  String get id;
  @override
  UserReferenceDto? get assignee;
  @override
  TaskStatus get status;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardParticipationDtoImplCopyWith<_$DashboardParticipationDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}

DashboardTaskDto _$DashboardTaskDtoFromJson(Map<String, dynamic> json) {
  return _DashboardTaskDto.fromJson(json);
}

mixin _$DashboardTaskDto {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get categoryKey => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  String? get dueTime => throw _privateConstructorUsedError;
  int get estimatedDurationMinutes => throw _privateConstructorUsedError;
  TaskKind get kind => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  TaskOrigin get origin => throw _privateConstructorUsedError;
  List<DashboardParticipationDto> get participations =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardTaskDtoCopyWith<DashboardTaskDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardTaskDtoCopyWith<$Res> {
  factory $DashboardTaskDtoCopyWith(
    DashboardTaskDto value,
    $Res Function(DashboardTaskDto) then,
  ) = _$DashboardTaskDtoCopyWithImpl<$Res, DashboardTaskDto>;
  @useResult
  $Res call({
    String id,
    String title,
    String categoryKey,
    String categoryName,
    DateTime dueDate,
    String? dueTime,
    int estimatedDurationMinutes,
    TaskKind kind,
    TaskStatus status,
    TaskOrigin origin,
    List<DashboardParticipationDto> participations,
  });
}

class _$DashboardTaskDtoCopyWithImpl<$Res, $Val extends DashboardTaskDto>
    implements $DashboardTaskDtoCopyWith<$Res> {
  _$DashboardTaskDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? categoryKey = null,
    Object? categoryName = null,
    Object? dueDate = null,
    Object? dueTime = freezed,
    Object? estimatedDurationMinutes = null,
    Object? kind = null,
    Object? status = null,
    Object? origin = null,
    Object? participations = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            title: null == title ? _value.title : title as String,
            categoryKey: null == categoryKey
                ? _value.categoryKey
                : categoryKey as String,
            categoryName: null == categoryName
                ? _value.categoryName
                : categoryName as String,
            dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
            dueTime: freezed == dueTime ? _value.dueTime : dueTime as String?,
            estimatedDurationMinutes: null == estimatedDurationMinutes
                ? _value.estimatedDurationMinutes
                : estimatedDurationMinutes as int,
            kind: null == kind ? _value.kind : kind as TaskKind,
            status: null == status ? _value.status : status as TaskStatus,
            origin: null == origin ? _value.origin : origin as TaskOrigin,
            participations: null == participations
                ? _value.participations
                : participations as List<DashboardParticipationDto>,
          )
          as $Val,
    );
  }
}

abstract class _$$DashboardTaskDtoImplCopyWith<$Res>
    implements $DashboardTaskDtoCopyWith<$Res> {
  factory _$$DashboardTaskDtoImplCopyWith(
    _$DashboardTaskDtoImpl value,
    $Res Function(_$DashboardTaskDtoImpl) then,
  ) = __$$DashboardTaskDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String categoryKey,
    String categoryName,
    DateTime dueDate,
    String? dueTime,
    int estimatedDurationMinutes,
    TaskKind kind,
    TaskStatus status,
    TaskOrigin origin,
    List<DashboardParticipationDto> participations,
  });
}

class __$$DashboardTaskDtoImplCopyWithImpl<$Res>
    extends _$DashboardTaskDtoCopyWithImpl<$Res, _$DashboardTaskDtoImpl>
    implements _$$DashboardTaskDtoImplCopyWith<$Res> {
  __$$DashboardTaskDtoImplCopyWithImpl(
    _$DashboardTaskDtoImpl _value,
    $Res Function(_$DashboardTaskDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? categoryKey = null,
    Object? categoryName = null,
    Object? dueDate = null,
    Object? dueTime = freezed,
    Object? estimatedDurationMinutes = null,
    Object? kind = null,
    Object? status = null,
    Object? origin = null,
    Object? participations = null,
  }) {
    return _then(
      _$DashboardTaskDtoImpl(
        id: null == id ? _value.id : id as String,
        title: null == title ? _value.title : title as String,
        categoryKey: null == categoryKey
            ? _value.categoryKey
            : categoryKey as String,
        categoryName: null == categoryName
            ? _value.categoryName
            : categoryName as String,
        dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
        dueTime: freezed == dueTime ? _value.dueTime : dueTime as String?,
        estimatedDurationMinutes: null == estimatedDurationMinutes
            ? _value.estimatedDurationMinutes
            : estimatedDurationMinutes as int,
        kind: null == kind ? _value.kind : kind as TaskKind,
        status: null == status ? _value.status : status as TaskStatus,
        origin: null == origin ? _value.origin : origin as TaskOrigin,
        participations: null == participations
            ? _value._participations
            : participations as List<DashboardParticipationDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$DashboardTaskDtoImpl extends _DashboardTaskDto {
  const _$DashboardTaskDtoImpl({
    required this.id,
    required this.title,
    required this.categoryKey,
    required this.categoryName,
    required this.dueDate,
    required this.dueTime,
    required this.estimatedDurationMinutes,
    required this.kind,
    required this.status,
    required this.origin,
    required final List<DashboardParticipationDto> participations,
  }) : _participations = participations,
       super._();

  factory _$DashboardTaskDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardTaskDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String categoryKey;
  @override
  final String categoryName;
  @override
  final DateTime dueDate;
  @override
  final String? dueTime;
  @override
  final int estimatedDurationMinutes;
  @override
  final TaskKind kind;
  @override
  final TaskStatus status;
  @override
  final TaskOrigin origin;
  final List<DashboardParticipationDto> _participations;
  @override
  List<DashboardParticipationDto> get participations {
    if (_participations is EqualUnmodifiableListView) return _participations;
    return EqualUnmodifiableListView(_participations);
  }

  @override
  String toString() {
    return 'DashboardTaskDto(id: $id, title: $title, categoryKey: $categoryKey, categoryName: $categoryName, dueDate: $dueDate, dueTime: $dueTime, estimatedDurationMinutes: $estimatedDurationMinutes, kind: $kind, status: $status, origin: $origin, participations: $participations)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardTaskDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.categoryKey, categoryKey) ||
                other.categoryKey == categoryKey) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.dueTime, dueTime) || other.dueTime == dueTime) &&
            (identical(
                  other.estimatedDurationMinutes,
                  estimatedDurationMinutes,
                ) ||
                other.estimatedDurationMinutes == estimatedDurationMinutes) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.origin, origin) || other.origin == origin) &&
            const DeepCollectionEquality().equals(
              other._participations,
              _participations,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    categoryKey,
    categoryName,
    dueDate,
    dueTime,
    estimatedDurationMinutes,
    kind,
    status,
    origin,
    const DeepCollectionEquality().hash(_participations),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardTaskDtoImplCopyWith<_$DashboardTaskDtoImpl> get copyWith =>
      __$$DashboardTaskDtoImplCopyWithImpl<_$DashboardTaskDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardTaskDtoImplToJson(this);
  }
}

abstract class _DashboardTaskDto extends DashboardTaskDto {
  const factory _DashboardTaskDto({
    required final String id,
    required final String title,
    required final String categoryKey,
    required final String categoryName,
    required final DateTime dueDate,
    required final String? dueTime,
    required final int estimatedDurationMinutes,
    required final TaskKind kind,
    required final TaskStatus status,
    required final TaskOrigin origin,
    required final List<DashboardParticipationDto> participations,
  }) = _$DashboardTaskDtoImpl;
  const _DashboardTaskDto._() : super._();

  factory _DashboardTaskDto.fromJson(Map<String, dynamic> json) =
      _$DashboardTaskDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get categoryKey;
  @override
  String get categoryName;
  @override
  DateTime get dueDate;
  @override
  String? get dueTime;
  @override
  int get estimatedDurationMinutes;
  @override
  TaskKind get kind;
  @override
  TaskStatus get status;
  @override
  TaskOrigin get origin;
  @override
  List<DashboardParticipationDto> get participations;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardTaskDtoImplCopyWith<_$DashboardTaskDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DateRangeDto _$DateRangeDtoFromJson(Map<String, dynamic> json) {
  return _DateRangeDto.fromJson(json);
}

mixin _$DateRangeDto {
  DateTime get start => throw _privateConstructorUsedError;
  DateTime get end => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DateRangeDtoCopyWith<DateRangeDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DateRangeDtoCopyWith<$Res> {
  factory $DateRangeDtoCopyWith(
    DateRangeDto value,
    $Res Function(DateRangeDto) then,
  ) = _$DateRangeDtoCopyWithImpl<$Res, DateRangeDto>;
  @useResult
  $Res call({DateTime start, DateTime end});
}

class _$DateRangeDtoCopyWithImpl<$Res, $Val extends DateRangeDto>
    implements $DateRangeDtoCopyWith<$Res> {
  _$DateRangeDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? start = null, Object? end = null}) {
    return _then(
      _value.copyWith(
            start: null == start ? _value.start : start as DateTime,
            end: null == end ? _value.end : end as DateTime,
          )
          as $Val,
    );
  }
}

abstract class _$$DateRangeDtoImplCopyWith<$Res>
    implements $DateRangeDtoCopyWith<$Res> {
  factory _$$DateRangeDtoImplCopyWith(
    _$DateRangeDtoImpl value,
    $Res Function(_$DateRangeDtoImpl) then,
  ) = __$$DateRangeDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime start, DateTime end});
}

class __$$DateRangeDtoImplCopyWithImpl<$Res>
    extends _$DateRangeDtoCopyWithImpl<$Res, _$DateRangeDtoImpl>
    implements _$$DateRangeDtoImplCopyWith<$Res> {
  __$$DateRangeDtoImplCopyWithImpl(
    _$DateRangeDtoImpl _value,
    $Res Function(_$DateRangeDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? start = null, Object? end = null}) {
    return _then(
      _$DateRangeDtoImpl(
        start: null == start ? _value.start : start as DateTime,
        end: null == end ? _value.end : end as DateTime,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$DateRangeDtoImpl implements _DateRangeDto {
  const _$DateRangeDtoImpl({required this.start, required this.end});

  factory _$DateRangeDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$DateRangeDtoImplFromJson(json);

  @override
  final DateTime start;
  @override
  final DateTime end;

  @override
  String toString() {
    return 'DateRangeDto(start: $start, end: $end)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DateRangeDtoImpl &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, start, end);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DateRangeDtoImplCopyWith<_$DateRangeDtoImpl> get copyWith =>
      __$$DateRangeDtoImplCopyWithImpl<_$DateRangeDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DateRangeDtoImplToJson(this);
  }
}

abstract class _DateRangeDto implements DateRangeDto {
  const factory _DateRangeDto({
    required final DateTime start,
    required final DateTime end,
  }) = _$DateRangeDtoImpl;

  factory _DateRangeDto.fromJson(Map<String, dynamic> json) =
      _$DateRangeDtoImpl.fromJson;

  @override
  DateTime get start;
  @override
  DateTime get end;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DateRangeDtoImplCopyWith<_$DateRangeDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MyLoadDto _$MyLoadDtoFromJson(Map<String, dynamic> json) {
  return _MyLoadDto.fromJson(json);
}

mixin _$MyLoadDto {
  int? get capacityPercent => throw _privateConstructorUsedError;
  LoadFiguresDto get planned => throw _privateConstructorUsedError;
  LoadFiguresDto get completed => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MyLoadDtoCopyWith<MyLoadDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MyLoadDtoCopyWith<$Res> {
  factory $MyLoadDtoCopyWith(MyLoadDto value, $Res Function(MyLoadDto) then) =
      _$MyLoadDtoCopyWithImpl<$Res, MyLoadDto>;
  @useResult
  $Res call({
    int? capacityPercent,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
  });

  $LoadFiguresDtoCopyWith<$Res> get planned;
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class _$MyLoadDtoCopyWithImpl<$Res, $Val extends MyLoadDto>
    implements $MyLoadDtoCopyWith<$Res> {
  _$MyLoadDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
  }) {
    return _then(
      _value.copyWith(
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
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

abstract class _$$MyLoadDtoImplCopyWith<$Res>
    implements $MyLoadDtoCopyWith<$Res> {
  factory _$$MyLoadDtoImplCopyWith(
    _$MyLoadDtoImpl value,
    $Res Function(_$MyLoadDtoImpl) then,
  ) = __$$MyLoadDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int? capacityPercent,
    LoadFiguresDto planned,
    LoadFiguresDto completed,
  });

  @override
  $LoadFiguresDtoCopyWith<$Res> get planned;
  @override
  $LoadFiguresDtoCopyWith<$Res> get completed;
}

class __$$MyLoadDtoImplCopyWithImpl<$Res>
    extends _$MyLoadDtoCopyWithImpl<$Res, _$MyLoadDtoImpl>
    implements _$$MyLoadDtoImplCopyWith<$Res> {
  __$$MyLoadDtoImplCopyWithImpl(
    _$MyLoadDtoImpl _value,
    $Res Function(_$MyLoadDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
  }) {
    return _then(
      _$MyLoadDtoImpl(
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
        planned: null == planned ? _value.planned : planned as LoadFiguresDto,
        completed: null == completed
            ? _value.completed
            : completed as LoadFiguresDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$MyLoadDtoImpl implements _MyLoadDto {
  const _$MyLoadDtoImpl({
    required this.capacityPercent,
    required this.planned,
    required this.completed,
  });

  factory _$MyLoadDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MyLoadDtoImplFromJson(json);

  @override
  final int? capacityPercent;
  @override
  final LoadFiguresDto planned;
  @override
  final LoadFiguresDto completed;

  @override
  String toString() {
    return 'MyLoadDto(capacityPercent: $capacityPercent, planned: $planned, completed: $completed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MyLoadDtoImpl &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, capacityPercent, planned, completed);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MyLoadDtoImplCopyWith<_$MyLoadDtoImpl> get copyWith =>
      __$$MyLoadDtoImplCopyWithImpl<_$MyLoadDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MyLoadDtoImplToJson(this);
  }
}

abstract class _MyLoadDto implements MyLoadDto {
  const factory _MyLoadDto({
    required final int? capacityPercent,
    required final LoadFiguresDto planned,
    required final LoadFiguresDto completed,
  }) = _$MyLoadDtoImpl;

  factory _MyLoadDto.fromJson(Map<String, dynamic> json) =
      _$MyLoadDtoImpl.fromJson;

  @override
  int? get capacityPercent;
  @override
  LoadFiguresDto get planned;
  @override
  LoadFiguresDto get completed;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MyLoadDtoImplCopyWith<_$MyLoadDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DashboardDto _$DashboardDtoFromJson(Map<String, dynamic> json) {
  return _DashboardDto.fromJson(json);
}

mixin _$DashboardDto {
  HouseholdSummaryDto get household => throw _privateConstructorUsedError;
  DateRangeDto get week => throw _privateConstructorUsedError;
  MyLoadDto get myLoad => throw _privateConstructorUsedError;
  List<DashboardTaskDto> get overdue => throw _privateConstructorUsedError;
  List<DashboardTaskDto> get today => throw _privateConstructorUsedError;
  List<DashboardTaskDto> get available => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardDtoCopyWith<DashboardDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardDtoCopyWith<$Res> {
  factory $DashboardDtoCopyWith(
    DashboardDto value,
    $Res Function(DashboardDto) then,
  ) = _$DashboardDtoCopyWithImpl<$Res, DashboardDto>;
  @useResult
  $Res call({
    HouseholdSummaryDto household,
    DateRangeDto week,
    MyLoadDto myLoad,
    List<DashboardTaskDto> overdue,
    List<DashboardTaskDto> today,
    List<DashboardTaskDto> available,
  });

  $HouseholdSummaryDtoCopyWith<$Res> get household;
  $DateRangeDtoCopyWith<$Res> get week;
  $MyLoadDtoCopyWith<$Res> get myLoad;
}

class _$DashboardDtoCopyWithImpl<$Res, $Val extends DashboardDto>
    implements $DashboardDtoCopyWith<$Res> {
  _$DashboardDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? week = null,
    Object? myLoad = null,
    Object? overdue = null,
    Object? today = null,
    Object? available = null,
  }) {
    return _then(
      _value.copyWith(
            household: null == household
                ? _value.household
                : household as HouseholdSummaryDto,
            week: null == week ? _value.week : week as DateRangeDto,
            myLoad: null == myLoad ? _value.myLoad : myLoad as MyLoadDto,
            overdue: null == overdue
                ? _value.overdue
                : overdue as List<DashboardTaskDto>,
            today: null == today
                ? _value.today
                : today as List<DashboardTaskDto>,
            available: null == available
                ? _value.available
                : available as List<DashboardTaskDto>,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $HouseholdSummaryDtoCopyWith<$Res> get household {
    return $HouseholdSummaryDtoCopyWith<$Res>(_value.household, (value) {
      return _then(_value.copyWith(household: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $DateRangeDtoCopyWith<$Res> get week {
    return $DateRangeDtoCopyWith<$Res>(_value.week, (value) {
      return _then(_value.copyWith(week: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $MyLoadDtoCopyWith<$Res> get myLoad {
    return $MyLoadDtoCopyWith<$Res>(_value.myLoad, (value) {
      return _then(_value.copyWith(myLoad: value) as $Val);
    });
  }
}

abstract class _$$DashboardDtoImplCopyWith<$Res>
    implements $DashboardDtoCopyWith<$Res> {
  factory _$$DashboardDtoImplCopyWith(
    _$DashboardDtoImpl value,
    $Res Function(_$DashboardDtoImpl) then,
  ) = __$$DashboardDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    HouseholdSummaryDto household,
    DateRangeDto week,
    MyLoadDto myLoad,
    List<DashboardTaskDto> overdue,
    List<DashboardTaskDto> today,
    List<DashboardTaskDto> available,
  });

  @override
  $HouseholdSummaryDtoCopyWith<$Res> get household;
  @override
  $DateRangeDtoCopyWith<$Res> get week;
  @override
  $MyLoadDtoCopyWith<$Res> get myLoad;
}

class __$$DashboardDtoImplCopyWithImpl<$Res>
    extends _$DashboardDtoCopyWithImpl<$Res, _$DashboardDtoImpl>
    implements _$$DashboardDtoImplCopyWith<$Res> {
  __$$DashboardDtoImplCopyWithImpl(
    _$DashboardDtoImpl _value,
    $Res Function(_$DashboardDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? week = null,
    Object? myLoad = null,
    Object? overdue = null,
    Object? today = null,
    Object? available = null,
  }) {
    return _then(
      _$DashboardDtoImpl(
        household: null == household
            ? _value.household
            : household as HouseholdSummaryDto,
        week: null == week ? _value.week : week as DateRangeDto,
        myLoad: null == myLoad ? _value.myLoad : myLoad as MyLoadDto,
        overdue: null == overdue
            ? _value._overdue
            : overdue as List<DashboardTaskDto>,
        today: null == today ? _value._today : today as List<DashboardTaskDto>,
        available: null == available
            ? _value._available
            : available as List<DashboardTaskDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$DashboardDtoImpl extends _DashboardDto {
  const _$DashboardDtoImpl({
    required this.household,
    required this.week,
    required this.myLoad,
    required final List<DashboardTaskDto> overdue,
    required final List<DashboardTaskDto> today,
    required final List<DashboardTaskDto> available,
  }) : _overdue = overdue,
       _today = today,
       _available = available,
       super._();

  factory _$DashboardDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardDtoImplFromJson(json);

  @override
  final HouseholdSummaryDto household;
  @override
  final DateRangeDto week;
  @override
  final MyLoadDto myLoad;
  final List<DashboardTaskDto> _overdue;
  @override
  List<DashboardTaskDto> get overdue {
    if (_overdue is EqualUnmodifiableListView) return _overdue;
    return EqualUnmodifiableListView(_overdue);
  }

  final List<DashboardTaskDto> _today;
  @override
  List<DashboardTaskDto> get today {
    if (_today is EqualUnmodifiableListView) return _today;
    return EqualUnmodifiableListView(_today);
  }

  final List<DashboardTaskDto> _available;
  @override
  List<DashboardTaskDto> get available {
    if (_available is EqualUnmodifiableListView) return _available;
    return EqualUnmodifiableListView(_available);
  }

  @override
  String toString() {
    return 'DashboardDto(household: $household, week: $week, myLoad: $myLoad, overdue: $overdue, today: $today, available: $available)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardDtoImpl &&
            (identical(other.household, household) ||
                other.household == household) &&
            (identical(other.week, week) || other.week == week) &&
            (identical(other.myLoad, myLoad) || other.myLoad == myLoad) &&
            const DeepCollectionEquality().equals(other._overdue, _overdue) &&
            const DeepCollectionEquality().equals(other._today, _today) &&
            const DeepCollectionEquality().equals(
              other._available,
              _available,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    household,
    week,
    myLoad,
    const DeepCollectionEquality().hash(_overdue),
    const DeepCollectionEquality().hash(_today),
    const DeepCollectionEquality().hash(_available),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardDtoImplCopyWith<_$DashboardDtoImpl> get copyWith =>
      __$$DashboardDtoImplCopyWithImpl<_$DashboardDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardDtoImplToJson(this);
  }
}

abstract class _DashboardDto extends DashboardDto {
  const factory _DashboardDto({
    required final HouseholdSummaryDto household,
    required final DateRangeDto week,
    required final MyLoadDto myLoad,
    required final List<DashboardTaskDto> overdue,
    required final List<DashboardTaskDto> today,
    required final List<DashboardTaskDto> available,
  }) = _$DashboardDtoImpl;
  const _DashboardDto._() : super._();

  factory _DashboardDto.fromJson(Map<String, dynamic> json) =
      _$DashboardDtoImpl.fromJson;

  @override
  HouseholdSummaryDto get household;
  @override
  DateRangeDto get week;
  @override
  MyLoadDto get myLoad;
  @override
  List<DashboardTaskDto> get overdue;
  @override
  List<DashboardTaskDto> get today;
  @override
  List<DashboardTaskDto> get available;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardDtoImplCopyWith<_$DashboardDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
