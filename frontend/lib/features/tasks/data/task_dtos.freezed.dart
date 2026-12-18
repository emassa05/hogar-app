part of 'task_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TaskPersonDto _$TaskPersonDtoFromJson(Map<String, dynamic> json) {
  return _TaskPersonDto.fromJson(json);
}

mixin _$TaskPersonDto {
  String get userId => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  AvatarChoice? get avatar => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskPersonDtoCopyWith<TaskPersonDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskPersonDtoCopyWith<$Res> {
  factory $TaskPersonDtoCopyWith(
    TaskPersonDto value,
    $Res Function(TaskPersonDto) then,
  ) = _$TaskPersonDtoCopyWithImpl<$Res, TaskPersonDto>;
  @useResult
  $Res call({
    String userId,
    String displayName,
    AvatarChoice? avatar,
    bool isActive,
  });
}

class _$TaskPersonDtoCopyWithImpl<$Res, $Val extends TaskPersonDto>
    implements $TaskPersonDtoCopyWith<$Res> {
  _$TaskPersonDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? displayName = null,
    Object? avatar = freezed,
    Object? isActive = null,
  }) {
    return _then(
      _value.copyWith(
            userId: null == userId ? _value.userId : userId as String,
            displayName: null == displayName
                ? _value.displayName
                : displayName as String,
            avatar: freezed == avatar ? _value.avatar : avatar as AvatarChoice?,
            isActive: null == isActive ? _value.isActive : isActive as bool,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskPersonDtoImplCopyWith<$Res>
    implements $TaskPersonDtoCopyWith<$Res> {
  factory _$$TaskPersonDtoImplCopyWith(
    _$TaskPersonDtoImpl value,
    $Res Function(_$TaskPersonDtoImpl) then,
  ) = __$$TaskPersonDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String userId,
    String displayName,
    AvatarChoice? avatar,
    bool isActive,
  });
}

class __$$TaskPersonDtoImplCopyWithImpl<$Res>
    extends _$TaskPersonDtoCopyWithImpl<$Res, _$TaskPersonDtoImpl>
    implements _$$TaskPersonDtoImplCopyWith<$Res> {
  __$$TaskPersonDtoImplCopyWithImpl(
    _$TaskPersonDtoImpl _value,
    $Res Function(_$TaskPersonDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? displayName = null,
    Object? avatar = freezed,
    Object? isActive = null,
  }) {
    return _then(
      _$TaskPersonDtoImpl(
        userId: null == userId ? _value.userId : userId as String,
        displayName: null == displayName
            ? _value.displayName
            : displayName as String,
        avatar: freezed == avatar ? _value.avatar : avatar as AvatarChoice?,
        isActive: null == isActive ? _value.isActive : isActive as bool,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TaskPersonDtoImpl extends _TaskPersonDto {
  const _$TaskPersonDtoImpl({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.isActive,
  }) : super._();

  factory _$TaskPersonDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskPersonDtoImplFromJson(json);

  @override
  final String userId;
  @override
  final String displayName;
  @override
  final AvatarChoice? avatar;
  @override
  final bool isActive;

  @override
  String toString() {
    return 'TaskPersonDto(userId: $userId, displayName: $displayName, avatar: $avatar, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskPersonDtoImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.avatar, avatar) || other.avatar == avatar) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, userId, displayName, avatar, isActive);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskPersonDtoImplCopyWith<_$TaskPersonDtoImpl> get copyWith =>
      __$$TaskPersonDtoImplCopyWithImpl<_$TaskPersonDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskPersonDtoImplToJson(this);
  }
}

abstract class _TaskPersonDto extends TaskPersonDto {
  const factory _TaskPersonDto({
    required final String userId,
    required final String displayName,
    required final AvatarChoice? avatar,
    required final bool isActive,
  }) = _$TaskPersonDtoImpl;
  const _TaskPersonDto._() : super._();

  factory _TaskPersonDto.fromJson(Map<String, dynamic> json) =
      _$TaskPersonDtoImpl.fromJson;

  @override
  String get userId;
  @override
  String get displayName;
  @override
  AvatarChoice? get avatar;
  @override
  bool get isActive;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskPersonDtoImplCopyWith<_$TaskPersonDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ParticipationDto _$ParticipationDtoFromJson(Map<String, dynamic> json) {
  return _ParticipationDto.fromJson(json);
}

mixin _$ParticipationDto {
  String get id => throw _privateConstructorUsedError;
  TaskPersonDto? get assignee => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  int? get actualDurationMinutes => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $ParticipationDtoCopyWith<ParticipationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $ParticipationDtoCopyWith<$Res> {
  factory $ParticipationDtoCopyWith(
    ParticipationDto value,
    $Res Function(ParticipationDto) then,
  ) = _$ParticipationDtoCopyWithImpl<$Res, ParticipationDto>;
  @useResult
  $Res call({
    String id,
    TaskPersonDto? assignee,
    TaskStatus status,
    DateTime? completedAt,
    int? actualDurationMinutes,
  });

  $TaskPersonDtoCopyWith<$Res>? get assignee;
}

class _$ParticipationDtoCopyWithImpl<$Res, $Val extends ParticipationDto>
    implements $ParticipationDtoCopyWith<$Res> {
  _$ParticipationDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? assignee = freezed,
    Object? status = null,
    Object? completedAt = freezed,
    Object? actualDurationMinutes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            assignee: freezed == assignee
                ? _value.assignee
                : assignee as TaskPersonDto?,
            status: null == status ? _value.status : status as TaskStatus,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt as DateTime?,
            actualDurationMinutes: freezed == actualDurationMinutes
                ? _value.actualDurationMinutes
                : actualDurationMinutes as int?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $TaskPersonDtoCopyWith<$Res>? get assignee {
    if (_value.assignee == null) {
      return null;
    }

    return $TaskPersonDtoCopyWith<$Res>(_value.assignee!, (value) {
      return _then(_value.copyWith(assignee: value) as $Val);
    });
  }
}

abstract class _$$ParticipationDtoImplCopyWith<$Res>
    implements $ParticipationDtoCopyWith<$Res> {
  factory _$$ParticipationDtoImplCopyWith(
    _$ParticipationDtoImpl value,
    $Res Function(_$ParticipationDtoImpl) then,
  ) = __$$ParticipationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    TaskPersonDto? assignee,
    TaskStatus status,
    DateTime? completedAt,
    int? actualDurationMinutes,
  });

  @override
  $TaskPersonDtoCopyWith<$Res>? get assignee;
}

class __$$ParticipationDtoImplCopyWithImpl<$Res>
    extends _$ParticipationDtoCopyWithImpl<$Res, _$ParticipationDtoImpl>
    implements _$$ParticipationDtoImplCopyWith<$Res> {
  __$$ParticipationDtoImplCopyWithImpl(
    _$ParticipationDtoImpl _value,
    $Res Function(_$ParticipationDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? assignee = freezed,
    Object? status = null,
    Object? completedAt = freezed,
    Object? actualDurationMinutes = freezed,
  }) {
    return _then(
      _$ParticipationDtoImpl(
        id: null == id ? _value.id : id as String,
        assignee: freezed == assignee
            ? _value.assignee
            : assignee as TaskPersonDto?,
        status: null == status ? _value.status : status as TaskStatus,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt as DateTime?,
        actualDurationMinutes: freezed == actualDurationMinutes
            ? _value.actualDurationMinutes
            : actualDurationMinutes as int?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$ParticipationDtoImpl extends _ParticipationDto {
  const _$ParticipationDtoImpl({
    required this.id,
    required this.assignee,
    required this.status,
    required this.completedAt,
    required this.actualDurationMinutes,
  }) : super._();

  factory _$ParticipationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ParticipationDtoImplFromJson(json);

  @override
  final String id;
  @override
  final TaskPersonDto? assignee;
  @override
  final TaskStatus status;
  @override
  final DateTime? completedAt;
  @override
  final int? actualDurationMinutes;

  @override
  String toString() {
    return 'ParticipationDto(id: $id, assignee: $assignee, status: $status, completedAt: $completedAt, actualDurationMinutes: $actualDurationMinutes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParticipationDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.assignee, assignee) ||
                other.assignee == assignee) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.actualDurationMinutes, actualDurationMinutes) ||
                other.actualDurationMinutes == actualDurationMinutes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    assignee,
    status,
    completedAt,
    actualDurationMinutes,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ParticipationDtoImplCopyWith<_$ParticipationDtoImpl> get copyWith =>
      __$$ParticipationDtoImplCopyWithImpl<_$ParticipationDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ParticipationDtoImplToJson(this);
  }
}

abstract class _ParticipationDto extends ParticipationDto {
  const factory _ParticipationDto({
    required final String id,
    required final TaskPersonDto? assignee,
    required final TaskStatus status,
    required final DateTime? completedAt,
    required final int? actualDurationMinutes,
  }) = _$ParticipationDtoImpl;
  const _ParticipationDto._() : super._();

  factory _ParticipationDto.fromJson(Map<String, dynamic> json) =
      _$ParticipationDtoImpl.fromJson;

  @override
  String get id;
  @override
  TaskPersonDto? get assignee;
  @override
  TaskStatus get status;
  @override
  DateTime? get completedAt;
  @override
  int? get actualDurationMinutes;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ParticipationDtoImplCopyWith<_$ParticipationDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskDto _$TaskDtoFromJson(Map<String, dynamic> json) {
  return _TaskDto.fromJson(json);
}

mixin _$TaskDto {
  String get id => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String get categoryKey => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  String? get activityKey => throw _privateConstructorUsedError;
  String? get activityName => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  String? get dueTime => throw _privateConstructorUsedError;
  int get estimatedDurationMinutes => throw _privateConstructorUsedError;
  int get effort => throw _privateConstructorUsedError;
  int get mentalLoad => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  TaskKind get kind => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  TaskOrigin get origin => throw _privateConstructorUsedError;
  List<ParticipationDto> get participations =>
      throw _privateConstructorUsedError;
  double? get referenceDurationMinutes => throw _privateConstructorUsedError;
  double get loadShare => throw _privateConstructorUsedError;
  String? get routineId => throw _privateConstructorUsedError;
  TaskPersonDto get createdBy => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskDtoCopyWith<TaskDto> get copyWith => throw _privateConstructorUsedError;
}

abstract class $TaskDtoCopyWith<$Res> {
  factory $TaskDtoCopyWith(TaskDto value, $Res Function(TaskDto) then) =
      _$TaskDtoCopyWithImpl<$Res, TaskDto>;
  @useResult
  $Res call({
    String id,
    String householdId,
    String title,
    String? description,
    String categoryKey,
    String categoryName,
    String? activityKey,
    String? activityName,
    DateTime dueDate,
    String? dueTime,
    int estimatedDurationMinutes,
    int effort,
    int mentalLoad,
    TaskPriority priority,
    TaskKind kind,
    TaskStatus status,
    TaskOrigin origin,
    List<ParticipationDto> participations,
    double? referenceDurationMinutes,
    double loadShare,
    String? routineId,
    TaskPersonDto createdBy,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? completedAt,
    int version,
  });

  $TaskPersonDtoCopyWith<$Res> get createdBy;
}

class _$TaskDtoCopyWithImpl<$Res, $Val extends TaskDto>
    implements $TaskDtoCopyWith<$Res> {
  _$TaskDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? title = null,
    Object? description = freezed,
    Object? categoryKey = null,
    Object? categoryName = null,
    Object? activityKey = freezed,
    Object? activityName = freezed,
    Object? dueDate = null,
    Object? dueTime = freezed,
    Object? estimatedDurationMinutes = null,
    Object? effort = null,
    Object? mentalLoad = null,
    Object? priority = null,
    Object? kind = null,
    Object? status = null,
    Object? origin = null,
    Object? participations = null,
    Object? referenceDurationMinutes = freezed,
    Object? loadShare = null,
    Object? routineId = freezed,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? completedAt = freezed,
    Object? version = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            householdId: null == householdId
                ? _value.householdId
                : householdId as String,
            title: null == title ? _value.title : title as String,
            description: freezed == description
                ? _value.description
                : description as String?,
            categoryKey: null == categoryKey
                ? _value.categoryKey
                : categoryKey as String,
            categoryName: null == categoryName
                ? _value.categoryName
                : categoryName as String,
            activityKey: freezed == activityKey
                ? _value.activityKey
                : activityKey as String?,
            activityName: freezed == activityName
                ? _value.activityName
                : activityName as String?,
            dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
            dueTime: freezed == dueTime ? _value.dueTime : dueTime as String?,
            estimatedDurationMinutes: null == estimatedDurationMinutes
                ? _value.estimatedDurationMinutes
                : estimatedDurationMinutes as int,
            effort: null == effort ? _value.effort : effort as int,
            mentalLoad: null == mentalLoad
                ? _value.mentalLoad
                : mentalLoad as int,
            priority: null == priority
                ? _value.priority
                : priority as TaskPriority,
            kind: null == kind ? _value.kind : kind as TaskKind,
            status: null == status ? _value.status : status as TaskStatus,
            origin: null == origin ? _value.origin : origin as TaskOrigin,
            participations: null == participations
                ? _value.participations
                : participations as List<ParticipationDto>,
            referenceDurationMinutes: freezed == referenceDurationMinutes
                ? _value.referenceDurationMinutes
                : referenceDurationMinutes as double?,
            loadShare: null == loadShare
                ? _value.loadShare
                : loadShare as double,
            routineId: freezed == routineId
                ? _value.routineId
                : routineId as String?,
            createdBy: null == createdBy
                ? _value.createdBy
                : createdBy as TaskPersonDto,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt as DateTime,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt as DateTime?,
            version: null == version ? _value.version : version as int,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $TaskPersonDtoCopyWith<$Res> get createdBy {
    return $TaskPersonDtoCopyWith<$Res>(_value.createdBy, (value) {
      return _then(_value.copyWith(createdBy: value) as $Val);
    });
  }
}

abstract class _$$TaskDtoImplCopyWith<$Res> implements $TaskDtoCopyWith<$Res> {
  factory _$$TaskDtoImplCopyWith(
    _$TaskDtoImpl value,
    $Res Function(_$TaskDtoImpl) then,
  ) = __$$TaskDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String householdId,
    String title,
    String? description,
    String categoryKey,
    String categoryName,
    String? activityKey,
    String? activityName,
    DateTime dueDate,
    String? dueTime,
    int estimatedDurationMinutes,
    int effort,
    int mentalLoad,
    TaskPriority priority,
    TaskKind kind,
    TaskStatus status,
    TaskOrigin origin,
    List<ParticipationDto> participations,
    double? referenceDurationMinutes,
    double loadShare,
    String? routineId,
    TaskPersonDto createdBy,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? completedAt,
    int version,
  });

  @override
  $TaskPersonDtoCopyWith<$Res> get createdBy;
}

class __$$TaskDtoImplCopyWithImpl<$Res>
    extends _$TaskDtoCopyWithImpl<$Res, _$TaskDtoImpl>
    implements _$$TaskDtoImplCopyWith<$Res> {
  __$$TaskDtoImplCopyWithImpl(
    _$TaskDtoImpl _value,
    $Res Function(_$TaskDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? householdId = null,
    Object? title = null,
    Object? description = freezed,
    Object? categoryKey = null,
    Object? categoryName = null,
    Object? activityKey = freezed,
    Object? activityName = freezed,
    Object? dueDate = null,
    Object? dueTime = freezed,
    Object? estimatedDurationMinutes = null,
    Object? effort = null,
    Object? mentalLoad = null,
    Object? priority = null,
    Object? kind = null,
    Object? status = null,
    Object? origin = null,
    Object? participations = null,
    Object? referenceDurationMinutes = freezed,
    Object? loadShare = null,
    Object? routineId = freezed,
    Object? createdBy = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? completedAt = freezed,
    Object? version = null,
  }) {
    return _then(
      _$TaskDtoImpl(
        id: null == id ? _value.id : id as String,
        householdId: null == householdId
            ? _value.householdId
            : householdId as String,
        title: null == title ? _value.title : title as String,
        description: freezed == description
            ? _value.description
            : description as String?,
        categoryKey: null == categoryKey
            ? _value.categoryKey
            : categoryKey as String,
        categoryName: null == categoryName
            ? _value.categoryName
            : categoryName as String,
        activityKey: freezed == activityKey
            ? _value.activityKey
            : activityKey as String?,
        activityName: freezed == activityName
            ? _value.activityName
            : activityName as String?,
        dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
        dueTime: freezed == dueTime ? _value.dueTime : dueTime as String?,
        estimatedDurationMinutes: null == estimatedDurationMinutes
            ? _value.estimatedDurationMinutes
            : estimatedDurationMinutes as int,
        effort: null == effort ? _value.effort : effort as int,
        mentalLoad: null == mentalLoad ? _value.mentalLoad : mentalLoad as int,
        priority: null == priority ? _value.priority : priority as TaskPriority,
        kind: null == kind ? _value.kind : kind as TaskKind,
        status: null == status ? _value.status : status as TaskStatus,
        origin: null == origin ? _value.origin : origin as TaskOrigin,
        participations: null == participations
            ? _value._participations
            : participations as List<ParticipationDto>,
        referenceDurationMinutes: freezed == referenceDurationMinutes
            ? _value.referenceDurationMinutes
            : referenceDurationMinutes as double?,
        loadShare: null == loadShare ? _value.loadShare : loadShare as double,
        routineId: freezed == routineId
            ? _value.routineId
            : routineId as String?,
        createdBy: null == createdBy
            ? _value.createdBy
            : createdBy as TaskPersonDto,
        createdAt: null == createdAt ? _value.createdAt : createdAt as DateTime,
        updatedAt: null == updatedAt ? _value.updatedAt : updatedAt as DateTime,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt as DateTime?,
        version: null == version ? _value.version : version as int,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TaskDtoImpl extends _TaskDto {
  const _$TaskDtoImpl({
    required this.id,
    required this.householdId,
    required this.title,
    required this.description,
    required this.categoryKey,
    required this.categoryName,
    required this.activityKey,
    required this.activityName,
    required this.dueDate,
    required this.dueTime,
    required this.estimatedDurationMinutes,
    required this.effort,
    required this.mentalLoad,
    required this.priority,
    required this.kind,
    required this.status,
    required this.origin,
    required final List<ParticipationDto> participations,
    required this.referenceDurationMinutes,
    required this.loadShare,
    required this.routineId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.completedAt,
    required this.version,
  }) : _participations = participations,
       super._();

  factory _$TaskDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String householdId;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String categoryKey;
  @override
  final String categoryName;
  @override
  final String? activityKey;
  @override
  final String? activityName;
  @override
  final DateTime dueDate;
  @override
  final String? dueTime;
  @override
  final int estimatedDurationMinutes;
  @override
  final int effort;
  @override
  final int mentalLoad;
  @override
  final TaskPriority priority;
  @override
  final TaskKind kind;
  @override
  final TaskStatus status;
  @override
  final TaskOrigin origin;
  final List<ParticipationDto> _participations;
  @override
  List<ParticipationDto> get participations {
    if (_participations is EqualUnmodifiableListView) return _participations;
    return EqualUnmodifiableListView(_participations);
  }

  @override
  final double? referenceDurationMinutes;
  @override
  final double loadShare;
  @override
  final String? routineId;
  @override
  final TaskPersonDto createdBy;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? completedAt;
  @override
  final int version;

  @override
  String toString() {
    return 'TaskDto(id: $id, householdId: $householdId, title: $title, description: $description, categoryKey: $categoryKey, categoryName: $categoryName, activityKey: $activityKey, activityName: $activityName, dueDate: $dueDate, dueTime: $dueTime, estimatedDurationMinutes: $estimatedDurationMinutes, effort: $effort, mentalLoad: $mentalLoad, priority: $priority, kind: $kind, status: $status, origin: $origin, participations: $participations, referenceDurationMinutes: $referenceDurationMinutes, loadShare: $loadShare, routineId: $routineId, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, completedAt: $completedAt, version: $version)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.categoryKey, categoryKey) ||
                other.categoryKey == categoryKey) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.activityKey, activityKey) ||
                other.activityKey == activityKey) &&
            (identical(other.activityName, activityName) ||
                other.activityName == activityName) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.dueTime, dueTime) || other.dueTime == dueTime) &&
            (identical(
                  other.estimatedDurationMinutes,
                  estimatedDurationMinutes,
                ) ||
                other.estimatedDurationMinutes == estimatedDurationMinutes) &&
            (identical(other.effort, effort) || other.effort == effort) &&
            (identical(other.mentalLoad, mentalLoad) ||
                other.mentalLoad == mentalLoad) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.origin, origin) || other.origin == origin) &&
            const DeepCollectionEquality().equals(
              other._participations,
              _participations,
            ) &&
            (identical(
                  other.referenceDurationMinutes,
                  referenceDurationMinutes,
                ) ||
                other.referenceDurationMinutes == referenceDurationMinutes) &&
            (identical(other.loadShare, loadShare) ||
                other.loadShare == loadShare) &&
            (identical(other.routineId, routineId) ||
                other.routineId == routineId) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.version, version) || other.version == version));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    householdId,
    title,
    description,
    categoryKey,
    categoryName,
    activityKey,
    activityName,
    dueDate,
    dueTime,
    estimatedDurationMinutes,
    effort,
    mentalLoad,
    priority,
    kind,
    status,
    origin,
    const DeepCollectionEquality().hash(_participations),
    referenceDurationMinutes,
    loadShare,
    routineId,
    createdBy,
    createdAt,
    updatedAt,
    completedAt,
    version,
  ]);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskDtoImplCopyWith<_$TaskDtoImpl> get copyWith =>
      __$$TaskDtoImplCopyWithImpl<_$TaskDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskDtoImplToJson(this);
  }
}

abstract class _TaskDto extends TaskDto {
  const factory _TaskDto({
    required final String id,
    required final String householdId,
    required final String title,
    required final String? description,
    required final String categoryKey,
    required final String categoryName,
    required final String? activityKey,
    required final String? activityName,
    required final DateTime dueDate,
    required final String? dueTime,
    required final int estimatedDurationMinutes,
    required final int effort,
    required final int mentalLoad,
    required final TaskPriority priority,
    required final TaskKind kind,
    required final TaskStatus status,
    required final TaskOrigin origin,
    required final List<ParticipationDto> participations,
    required final double? referenceDurationMinutes,
    required final double loadShare,
    required final String? routineId,
    required final TaskPersonDto createdBy,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    required final DateTime? completedAt,
    required final int version,
  }) = _$TaskDtoImpl;
  const _TaskDto._() : super._();

  factory _TaskDto.fromJson(Map<String, dynamic> json) = _$TaskDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get householdId;
  @override
  String get title;
  @override
  String? get description;
  @override
  String get categoryKey;
  @override
  String get categoryName;
  @override
  String? get activityKey;
  @override
  String? get activityName;
  @override
  DateTime get dueDate;
  @override
  String? get dueTime;
  @override
  int get estimatedDurationMinutes;
  @override
  int get effort;
  @override
  int get mentalLoad;
  @override
  TaskPriority get priority;
  @override
  TaskKind get kind;
  @override
  TaskStatus get status;
  @override
  TaskOrigin get origin;
  @override
  List<ParticipationDto> get participations;
  @override
  double? get referenceDurationMinutes;
  @override
  double get loadShare;
  @override
  String? get routineId;
  @override
  TaskPersonDto get createdBy;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get completedAt;
  @override
  int get version;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskDtoImplCopyWith<_$TaskDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskPageDto _$TaskPageDtoFromJson(Map<String, dynamic> json) {
  return _TaskPageDto.fromJson(json);
}

mixin _$TaskPageDto {
  List<TaskDto> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskPageDtoCopyWith<TaskPageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskPageDtoCopyWith<$Res> {
  factory $TaskPageDtoCopyWith(
    TaskPageDto value,
    $Res Function(TaskPageDto) then,
  ) = _$TaskPageDtoCopyWithImpl<$Res, TaskPageDto>;
  @useResult
  $Res call({List<TaskDto> items, String? nextCursor});
}

class _$TaskPageDtoCopyWithImpl<$Res, $Val extends TaskPageDto>
    implements $TaskPageDtoCopyWith<$Res> {
  _$TaskPageDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<TaskDto>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskPageDtoImplCopyWith<$Res>
    implements $TaskPageDtoCopyWith<$Res> {
  factory _$$TaskPageDtoImplCopyWith(
    _$TaskPageDtoImpl value,
    $Res Function(_$TaskPageDtoImpl) then,
  ) = __$$TaskPageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<TaskDto> items, String? nextCursor});
}

class __$$TaskPageDtoImplCopyWithImpl<$Res>
    extends _$TaskPageDtoCopyWithImpl<$Res, _$TaskPageDtoImpl>
    implements _$$TaskPageDtoImplCopyWith<$Res> {
  __$$TaskPageDtoImplCopyWithImpl(
    _$TaskPageDtoImpl _value,
    $Res Function(_$TaskPageDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$TaskPageDtoImpl(
        items: null == items ? _value._items : items as List<TaskDto>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TaskPageDtoImpl extends _TaskPageDto {
  const _$TaskPageDtoImpl({
    required final List<TaskDto> items,
    required this.nextCursor,
  }) : _items = items,
       super._();

  factory _$TaskPageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskPageDtoImplFromJson(json);

  final List<TaskDto> _items;
  @override
  List<TaskDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'TaskPageDto(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskPageDtoImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskPageDtoImplCopyWith<_$TaskPageDtoImpl> get copyWith =>
      __$$TaskPageDtoImplCopyWithImpl<_$TaskPageDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskPageDtoImplToJson(this);
  }
}

abstract class _TaskPageDto extends TaskPageDto {
  const factory _TaskPageDto({
    required final List<TaskDto> items,
    required final String? nextCursor,
  }) = _$TaskPageDtoImpl;
  const _TaskPageDto._() : super._();

  factory _TaskPageDto.fromJson(Map<String, dynamic> json) =
      _$TaskPageDtoImpl.fromJson;

  @override
  List<TaskDto> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskPageDtoImplCopyWith<_$TaskPageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskEventDto _$TaskEventDtoFromJson(Map<String, dynamic> json) {
  return _TaskEventDto.fromJson(json);
}

mixin _$TaskEventDto {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: TaskEventType.unknown)
  TaskEventType get type => throw _privateConstructorUsedError;
  TaskPersonDto? get actor => throw _privateConstructorUsedError;
  DateTime get occurredAt => throw _privateConstructorUsedError;
  Map<String, dynamic> get data => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEventDtoCopyWith<TaskEventDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskEventDtoCopyWith<$Res> {
  factory $TaskEventDtoCopyWith(
    TaskEventDto value,
    $Res Function(TaskEventDto) then,
  ) = _$TaskEventDtoCopyWithImpl<$Res, TaskEventDto>;
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown) TaskEventType type,
    TaskPersonDto? actor,
    DateTime occurredAt,
    Map<String, dynamic> data,
  });

  $TaskPersonDtoCopyWith<$Res>? get actor;
}

class _$TaskEventDtoCopyWithImpl<$Res, $Val extends TaskEventDto>
    implements $TaskEventDtoCopyWith<$Res> {
  _$TaskEventDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? data = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            type: null == type ? _value.type : type as TaskEventType,
            actor: freezed == actor ? _value.actor : actor as TaskPersonDto?,
            occurredAt: null == occurredAt
                ? _value.occurredAt
                : occurredAt as DateTime,
            data: null == data ? _value.data : data as Map<String, dynamic>,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $TaskPersonDtoCopyWith<$Res>? get actor {
    if (_value.actor == null) {
      return null;
    }

    return $TaskPersonDtoCopyWith<$Res>(_value.actor!, (value) {
      return _then(_value.copyWith(actor: value) as $Val);
    });
  }
}

abstract class _$$TaskEventDtoImplCopyWith<$Res>
    implements $TaskEventDtoCopyWith<$Res> {
  factory _$$TaskEventDtoImplCopyWith(
    _$TaskEventDtoImpl value,
    $Res Function(_$TaskEventDtoImpl) then,
  ) = __$$TaskEventDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown) TaskEventType type,
    TaskPersonDto? actor,
    DateTime occurredAt,
    Map<String, dynamic> data,
  });

  @override
  $TaskPersonDtoCopyWith<$Res>? get actor;
}

class __$$TaskEventDtoImplCopyWithImpl<$Res>
    extends _$TaskEventDtoCopyWithImpl<$Res, _$TaskEventDtoImpl>
    implements _$$TaskEventDtoImplCopyWith<$Res> {
  __$$TaskEventDtoImplCopyWithImpl(
    _$TaskEventDtoImpl _value,
    $Res Function(_$TaskEventDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? data = null,
  }) {
    return _then(
      _$TaskEventDtoImpl(
        id: null == id ? _value.id : id as String,
        type: null == type ? _value.type : type as TaskEventType,
        actor: freezed == actor ? _value.actor : actor as TaskPersonDto?,
        occurredAt: null == occurredAt
            ? _value.occurredAt
            : occurredAt as DateTime,
        data: null == data ? _value._data : data as Map<String, dynamic>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TaskEventDtoImpl extends _TaskEventDto {
  const _$TaskEventDtoImpl({
    required this.id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown) required this.type,
    required this.actor,
    required this.occurredAt,
    required final Map<String, dynamic> data,
  }) : _data = data,
       super._();

  factory _$TaskEventDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskEventDtoImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(unknownEnumValue: TaskEventType.unknown)
  final TaskEventType type;
  @override
  final TaskPersonDto? actor;
  @override
  final DateTime occurredAt;
  final Map<String, dynamic> _data;
  @override
  Map<String, dynamic> get data {
    if (_data is EqualUnmodifiableMapView) return _data;
    return EqualUnmodifiableMapView(_data);
  }

  @override
  String toString() {
    return 'TaskEventDto(id: $id, type: $type, actor: $actor, occurredAt: $occurredAt, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEventDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.actor, actor) || other.actor == actor) &&
            (identical(other.occurredAt, occurredAt) ||
                other.occurredAt == occurredAt) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    actor,
    occurredAt,
    const DeepCollectionEquality().hash(_data),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEventDtoImplCopyWith<_$TaskEventDtoImpl> get copyWith =>
      __$$TaskEventDtoImplCopyWithImpl<_$TaskEventDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskEventDtoImplToJson(this);
  }
}

abstract class _TaskEventDto extends TaskEventDto {
  const factory _TaskEventDto({
    required final String id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown)
    required final TaskEventType type,
    required final TaskPersonDto? actor,
    required final DateTime occurredAt,
    required final Map<String, dynamic> data,
  }) = _$TaskEventDtoImpl;
  const _TaskEventDto._() : super._();

  factory _TaskEventDto.fromJson(Map<String, dynamic> json) =
      _$TaskEventDtoImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(unknownEnumValue: TaskEventType.unknown)
  TaskEventType get type;
  @override
  TaskPersonDto? get actor;
  @override
  DateTime get occurredAt;
  @override
  Map<String, dynamic> get data;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEventDtoImplCopyWith<_$TaskEventDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskEventPageDto _$TaskEventPageDtoFromJson(Map<String, dynamic> json) {
  return _TaskEventPageDto.fromJson(json);
}

mixin _$TaskEventPageDto {
  List<TaskEventDto> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEventPageDtoCopyWith<TaskEventPageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskEventPageDtoCopyWith<$Res> {
  factory $TaskEventPageDtoCopyWith(
    TaskEventPageDto value,
    $Res Function(TaskEventPageDto) then,
  ) = _$TaskEventPageDtoCopyWithImpl<$Res, TaskEventPageDto>;
  @useResult
  $Res call({List<TaskEventDto> items, String? nextCursor});
}

class _$TaskEventPageDtoCopyWithImpl<$Res, $Val extends TaskEventPageDto>
    implements $TaskEventPageDtoCopyWith<$Res> {
  _$TaskEventPageDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<TaskEventDto>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskEventPageDtoImplCopyWith<$Res>
    implements $TaskEventPageDtoCopyWith<$Res> {
  factory _$$TaskEventPageDtoImplCopyWith(
    _$TaskEventPageDtoImpl value,
    $Res Function(_$TaskEventPageDtoImpl) then,
  ) = __$$TaskEventPageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<TaskEventDto> items, String? nextCursor});
}

class __$$TaskEventPageDtoImplCopyWithImpl<$Res>
    extends _$TaskEventPageDtoCopyWithImpl<$Res, _$TaskEventPageDtoImpl>
    implements _$$TaskEventPageDtoImplCopyWith<$Res> {
  __$$TaskEventPageDtoImplCopyWithImpl(
    _$TaskEventPageDtoImpl _value,
    $Res Function(_$TaskEventPageDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$TaskEventPageDtoImpl(
        items: null == items ? _value._items : items as List<TaskEventDto>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$TaskEventPageDtoImpl extends _TaskEventPageDto {
  const _$TaskEventPageDtoImpl({
    required final List<TaskEventDto> items,
    required this.nextCursor,
  }) : _items = items,
       super._();

  factory _$TaskEventPageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskEventPageDtoImplFromJson(json);

  final List<TaskEventDto> _items;
  @override
  List<TaskEventDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'TaskEventPageDto(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEventPageDtoImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEventPageDtoImplCopyWith<_$TaskEventPageDtoImpl> get copyWith =>
      __$$TaskEventPageDtoImplCopyWithImpl<_$TaskEventPageDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskEventPageDtoImplToJson(this);
  }
}

abstract class _TaskEventPageDto extends TaskEventPageDto {
  const factory _TaskEventPageDto({
    required final List<TaskEventDto> items,
    required final String? nextCursor,
  }) = _$TaskEventPageDtoImpl;
  const _TaskEventPageDto._() : super._();

  factory _TaskEventPageDto.fromJson(Map<String, dynamic> json) =
      _$TaskEventPageDtoImpl.fromJson;

  @override
  List<TaskEventDto> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEventPageDtoImplCopyWith<_$TaskEventPageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
