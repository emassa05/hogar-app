part of 'task_entities.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$TaskPerson {
  String get userId => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  AvatarChoice? get avatar => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskPersonCopyWith<TaskPerson> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskPersonCopyWith<$Res> {
  factory $TaskPersonCopyWith(
    TaskPerson value,
    $Res Function(TaskPerson) then,
  ) = _$TaskPersonCopyWithImpl<$Res, TaskPerson>;
  @useResult
  $Res call({
    String userId,
    String displayName,
    AvatarChoice? avatar,
    bool isActive,
  });
}

class _$TaskPersonCopyWithImpl<$Res, $Val extends TaskPerson>
    implements $TaskPersonCopyWith<$Res> {
  _$TaskPersonCopyWithImpl(this._value, this._then);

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

abstract class _$$TaskPersonImplCopyWith<$Res>
    implements $TaskPersonCopyWith<$Res> {
  factory _$$TaskPersonImplCopyWith(
    _$TaskPersonImpl value,
    $Res Function(_$TaskPersonImpl) then,
  ) = __$$TaskPersonImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String userId,
    String displayName,
    AvatarChoice? avatar,
    bool isActive,
  });
}

class __$$TaskPersonImplCopyWithImpl<$Res>
    extends _$TaskPersonCopyWithImpl<$Res, _$TaskPersonImpl>
    implements _$$TaskPersonImplCopyWith<$Res> {
  __$$TaskPersonImplCopyWithImpl(
    _$TaskPersonImpl _value,
    $Res Function(_$TaskPersonImpl) _then,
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
      _$TaskPersonImpl(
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

class _$TaskPersonImpl implements _TaskPerson {
  const _$TaskPersonImpl({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.isActive,
  });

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
    return 'TaskPerson(userId: $userId, displayName: $displayName, avatar: $avatar, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskPersonImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.avatar, avatar) || other.avatar == avatar) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, userId, displayName, avatar, isActive);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskPersonImplCopyWith<_$TaskPersonImpl> get copyWith =>
      __$$TaskPersonImplCopyWithImpl<_$TaskPersonImpl>(this, _$identity);
}

abstract class _TaskPerson implements TaskPerson {
  const factory _TaskPerson({
    required final String userId,
    required final String displayName,
    required final AvatarChoice? avatar,
    required final bool isActive,
  }) = _$TaskPersonImpl;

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
  _$$TaskPersonImplCopyWith<_$TaskPersonImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$Participation {
  String get id => throw _privateConstructorUsedError;
  TaskPerson? get assignee => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  int? get actualDurationMinutes => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $ParticipationCopyWith<Participation> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $ParticipationCopyWith<$Res> {
  factory $ParticipationCopyWith(
    Participation value,
    $Res Function(Participation) then,
  ) = _$ParticipationCopyWithImpl<$Res, Participation>;
  @useResult
  $Res call({
    String id,
    TaskPerson? assignee,
    TaskStatus status,
    DateTime? completedAt,
    int? actualDurationMinutes,
  });

  $TaskPersonCopyWith<$Res>? get assignee;
}

class _$ParticipationCopyWithImpl<$Res, $Val extends Participation>
    implements $ParticipationCopyWith<$Res> {
  _$ParticipationCopyWithImpl(this._value, this._then);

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
                : assignee as TaskPerson?,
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
  $TaskPersonCopyWith<$Res>? get assignee {
    if (_value.assignee == null) {
      return null;
    }

    return $TaskPersonCopyWith<$Res>(_value.assignee!, (value) {
      return _then(_value.copyWith(assignee: value) as $Val);
    });
  }
}

abstract class _$$ParticipationImplCopyWith<$Res>
    implements $ParticipationCopyWith<$Res> {
  factory _$$ParticipationImplCopyWith(
    _$ParticipationImpl value,
    $Res Function(_$ParticipationImpl) then,
  ) = __$$ParticipationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    TaskPerson? assignee,
    TaskStatus status,
    DateTime? completedAt,
    int? actualDurationMinutes,
  });

  @override
  $TaskPersonCopyWith<$Res>? get assignee;
}

class __$$ParticipationImplCopyWithImpl<$Res>
    extends _$ParticipationCopyWithImpl<$Res, _$ParticipationImpl>
    implements _$$ParticipationImplCopyWith<$Res> {
  __$$ParticipationImplCopyWithImpl(
    _$ParticipationImpl _value,
    $Res Function(_$ParticipationImpl) _then,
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
      _$ParticipationImpl(
        id: null == id ? _value.id : id as String,
        assignee: freezed == assignee
            ? _value.assignee
            : assignee as TaskPerson?,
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

class _$ParticipationImpl extends _Participation {
  const _$ParticipationImpl({
    required this.id,
    required this.assignee,
    required this.status,
    required this.completedAt,
    required this.actualDurationMinutes,
  }) : super._();

  @override
  final String id;
  @override
  final TaskPerson? assignee;
  @override
  final TaskStatus status;
  @override
  final DateTime? completedAt;
  @override
  final int? actualDurationMinutes;

  @override
  String toString() {
    return 'Participation(id: $id, assignee: $assignee, status: $status, completedAt: $completedAt, actualDurationMinutes: $actualDurationMinutes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParticipationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.assignee, assignee) ||
                other.assignee == assignee) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.actualDurationMinutes, actualDurationMinutes) ||
                other.actualDurationMinutes == actualDurationMinutes));
  }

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
  _$$ParticipationImplCopyWith<_$ParticipationImpl> get copyWith =>
      __$$ParticipationImplCopyWithImpl<_$ParticipationImpl>(this, _$identity);
}

abstract class _Participation extends Participation {
  const factory _Participation({
    required final String id,
    required final TaskPerson? assignee,
    required final TaskStatus status,
    required final DateTime? completedAt,
    required final int? actualDurationMinutes,
  }) = _$ParticipationImpl;
  const _Participation._() : super._();

  @override
  String get id;
  @override
  TaskPerson? get assignee;
  @override
  TaskStatus get status;
  @override
  DateTime? get completedAt;
  @override
  int? get actualDurationMinutes;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ParticipationImplCopyWith<_$ParticipationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$HouseholdTask {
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
  List<Participation> get participations => throw _privateConstructorUsedError;
  double? get referenceDurationMinutes => throw _privateConstructorUsedError;
  double get loadShare => throw _privateConstructorUsedError;
  String? get routineId => throw _privateConstructorUsedError;
  TaskPerson get createdBy => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdTaskCopyWith<HouseholdTask> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HouseholdTaskCopyWith<$Res> {
  factory $HouseholdTaskCopyWith(
    HouseholdTask value,
    $Res Function(HouseholdTask) then,
  ) = _$HouseholdTaskCopyWithImpl<$Res, HouseholdTask>;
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
    List<Participation> participations,
    double? referenceDurationMinutes,
    double loadShare,
    String? routineId,
    TaskPerson createdBy,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? completedAt,
    int version,
  });

  $TaskPersonCopyWith<$Res> get createdBy;
}

class _$HouseholdTaskCopyWithImpl<$Res, $Val extends HouseholdTask>
    implements $HouseholdTaskCopyWith<$Res> {
  _$HouseholdTaskCopyWithImpl(this._value, this._then);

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
                : participations as List<Participation>,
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
                : createdBy as TaskPerson,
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
  $TaskPersonCopyWith<$Res> get createdBy {
    return $TaskPersonCopyWith<$Res>(_value.createdBy, (value) {
      return _then(_value.copyWith(createdBy: value) as $Val);
    });
  }
}

abstract class _$$HouseholdTaskImplCopyWith<$Res>
    implements $HouseholdTaskCopyWith<$Res> {
  factory _$$HouseholdTaskImplCopyWith(
    _$HouseholdTaskImpl value,
    $Res Function(_$HouseholdTaskImpl) then,
  ) = __$$HouseholdTaskImplCopyWithImpl<$Res>;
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
    List<Participation> participations,
    double? referenceDurationMinutes,
    double loadShare,
    String? routineId,
    TaskPerson createdBy,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? completedAt,
    int version,
  });

  @override
  $TaskPersonCopyWith<$Res> get createdBy;
}

class __$$HouseholdTaskImplCopyWithImpl<$Res>
    extends _$HouseholdTaskCopyWithImpl<$Res, _$HouseholdTaskImpl>
    implements _$$HouseholdTaskImplCopyWith<$Res> {
  __$$HouseholdTaskImplCopyWithImpl(
    _$HouseholdTaskImpl _value,
    $Res Function(_$HouseholdTaskImpl) _then,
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
      _$HouseholdTaskImpl(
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
            : participations as List<Participation>,
        referenceDurationMinutes: freezed == referenceDurationMinutes
            ? _value.referenceDurationMinutes
            : referenceDurationMinutes as double?,
        loadShare: null == loadShare ? _value.loadShare : loadShare as double,
        routineId: freezed == routineId
            ? _value.routineId
            : routineId as String?,
        createdBy: null == createdBy
            ? _value.createdBy
            : createdBy as TaskPerson,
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

class _$HouseholdTaskImpl extends _HouseholdTask {
  const _$HouseholdTaskImpl({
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
    required final List<Participation> participations,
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
  final List<Participation> _participations;
  @override
  List<Participation> get participations {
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
  final TaskPerson createdBy;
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
    return 'HouseholdTask(id: $id, householdId: $householdId, title: $title, description: $description, categoryKey: $categoryKey, categoryName: $categoryName, activityKey: $activityKey, activityName: $activityName, dueDate: $dueDate, dueTime: $dueTime, estimatedDurationMinutes: $estimatedDurationMinutes, effort: $effort, mentalLoad: $mentalLoad, priority: $priority, kind: $kind, status: $status, origin: $origin, participations: $participations, referenceDurationMinutes: $referenceDurationMinutes, loadShare: $loadShare, routineId: $routineId, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, completedAt: $completedAt, version: $version)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdTaskImpl &&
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
  _$$HouseholdTaskImplCopyWith<_$HouseholdTaskImpl> get copyWith =>
      __$$HouseholdTaskImplCopyWithImpl<_$HouseholdTaskImpl>(this, _$identity);
}

abstract class _HouseholdTask extends HouseholdTask {
  const factory _HouseholdTask({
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
    required final List<Participation> participations,
    required final double? referenceDurationMinutes,
    required final double loadShare,
    required final String? routineId,
    required final TaskPerson createdBy,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    required final DateTime? completedAt,
    required final int version,
  }) = _$HouseholdTaskImpl;
  const _HouseholdTask._() : super._();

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
  List<Participation> get participations;
  @override
  double? get referenceDurationMinutes;
  @override
  double get loadShare;
  @override
  String? get routineId;
  @override
  TaskPerson get createdBy;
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
  _$$HouseholdTaskImplCopyWith<_$HouseholdTaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskPage {
  List<HouseholdTask> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskPageCopyWith<TaskPage> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskPageCopyWith<$Res> {
  factory $TaskPageCopyWith(TaskPage value, $Res Function(TaskPage) then) =
      _$TaskPageCopyWithImpl<$Res, TaskPage>;
  @useResult
  $Res call({List<HouseholdTask> items, String? nextCursor});
}

class _$TaskPageCopyWithImpl<$Res, $Val extends TaskPage>
    implements $TaskPageCopyWith<$Res> {
  _$TaskPageCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<HouseholdTask>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskPageImplCopyWith<$Res>
    implements $TaskPageCopyWith<$Res> {
  factory _$$TaskPageImplCopyWith(
    _$TaskPageImpl value,
    $Res Function(_$TaskPageImpl) then,
  ) = __$$TaskPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<HouseholdTask> items, String? nextCursor});
}

class __$$TaskPageImplCopyWithImpl<$Res>
    extends _$TaskPageCopyWithImpl<$Res, _$TaskPageImpl>
    implements _$$TaskPageImplCopyWith<$Res> {
  __$$TaskPageImplCopyWithImpl(
    _$TaskPageImpl _value,
    $Res Function(_$TaskPageImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$TaskPageImpl(
        items: null == items ? _value._items : items as List<HouseholdTask>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

class _$TaskPageImpl implements _TaskPage {
  const _$TaskPageImpl({
    required final List<HouseholdTask> items,
    required this.nextCursor,
  }) : _items = items;

  final List<HouseholdTask> _items;
  @override
  List<HouseholdTask> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'TaskPage(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskPageImplCopyWith<_$TaskPageImpl> get copyWith =>
      __$$TaskPageImplCopyWithImpl<_$TaskPageImpl>(this, _$identity);
}

abstract class _TaskPage implements TaskPage {
  const factory _TaskPage({
    required final List<HouseholdTask> items,
    required final String? nextCursor,
  }) = _$TaskPageImpl;

  @override
  List<HouseholdTask> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskPageImplCopyWith<_$TaskPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskEvent {
  String get id => throw _privateConstructorUsedError;
  TaskEventType get type => throw _privateConstructorUsedError;
  TaskPerson? get actor => throw _privateConstructorUsedError;
  DateTime get occurredAt => throw _privateConstructorUsedError;
  int? get actualDurationMinutes => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEventCopyWith<TaskEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskEventCopyWith<$Res> {
  factory $TaskEventCopyWith(TaskEvent value, $Res Function(TaskEvent) then) =
      _$TaskEventCopyWithImpl<$Res, TaskEvent>;
  @useResult
  $Res call({
    String id,
    TaskEventType type,
    TaskPerson? actor,
    DateTime occurredAt,
    int? actualDurationMinutes,
  });

  $TaskPersonCopyWith<$Res>? get actor;
}

class _$TaskEventCopyWithImpl<$Res, $Val extends TaskEvent>
    implements $TaskEventCopyWith<$Res> {
  _$TaskEventCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? actualDurationMinutes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            type: null == type ? _value.type : type as TaskEventType,
            actor: freezed == actor ? _value.actor : actor as TaskPerson?,
            occurredAt: null == occurredAt
                ? _value.occurredAt
                : occurredAt as DateTime,
            actualDurationMinutes: freezed == actualDurationMinutes
                ? _value.actualDurationMinutes
                : actualDurationMinutes as int?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $TaskPersonCopyWith<$Res>? get actor {
    if (_value.actor == null) {
      return null;
    }

    return $TaskPersonCopyWith<$Res>(_value.actor!, (value) {
      return _then(_value.copyWith(actor: value) as $Val);
    });
  }
}

abstract class _$$TaskEventImplCopyWith<$Res>
    implements $TaskEventCopyWith<$Res> {
  factory _$$TaskEventImplCopyWith(
    _$TaskEventImpl value,
    $Res Function(_$TaskEventImpl) then,
  ) = __$$TaskEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    TaskEventType type,
    TaskPerson? actor,
    DateTime occurredAt,
    int? actualDurationMinutes,
  });

  @override
  $TaskPersonCopyWith<$Res>? get actor;
}

class __$$TaskEventImplCopyWithImpl<$Res>
    extends _$TaskEventCopyWithImpl<$Res, _$TaskEventImpl>
    implements _$$TaskEventImplCopyWith<$Res> {
  __$$TaskEventImplCopyWithImpl(
    _$TaskEventImpl _value,
    $Res Function(_$TaskEventImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? actualDurationMinutes = freezed,
  }) {
    return _then(
      _$TaskEventImpl(
        id: null == id ? _value.id : id as String,
        type: null == type ? _value.type : type as TaskEventType,
        actor: freezed == actor ? _value.actor : actor as TaskPerson?,
        occurredAt: null == occurredAt
            ? _value.occurredAt
            : occurredAt as DateTime,
        actualDurationMinutes: freezed == actualDurationMinutes
            ? _value.actualDurationMinutes
            : actualDurationMinutes as int?,
      ),
    );
  }
}

class _$TaskEventImpl implements _TaskEvent {
  const _$TaskEventImpl({
    required this.id,
    required this.type,
    required this.actor,
    required this.occurredAt,
    required this.actualDurationMinutes,
  });

  @override
  final String id;
  @override
  final TaskEventType type;
  @override
  final TaskPerson? actor;
  @override
  final DateTime occurredAt;
  @override
  final int? actualDurationMinutes;

  @override
  String toString() {
    return 'TaskEvent(id: $id, type: $type, actor: $actor, occurredAt: $occurredAt, actualDurationMinutes: $actualDurationMinutes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEventImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.actor, actor) || other.actor == actor) &&
            (identical(other.occurredAt, occurredAt) ||
                other.occurredAt == occurredAt) &&
            (identical(other.actualDurationMinutes, actualDurationMinutes) ||
                other.actualDurationMinutes == actualDurationMinutes));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    actor,
    occurredAt,
    actualDurationMinutes,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEventImplCopyWith<_$TaskEventImpl> get copyWith =>
      __$$TaskEventImplCopyWithImpl<_$TaskEventImpl>(this, _$identity);
}

abstract class _TaskEvent implements TaskEvent {
  const factory _TaskEvent({
    required final String id,
    required final TaskEventType type,
    required final TaskPerson? actor,
    required final DateTime occurredAt,
    required final int? actualDurationMinutes,
  }) = _$TaskEventImpl;

  @override
  String get id;
  @override
  TaskEventType get type;
  @override
  TaskPerson? get actor;
  @override
  DateTime get occurredAt;
  @override
  int? get actualDurationMinutes;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEventImplCopyWith<_$TaskEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskEventPage {
  List<TaskEvent> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEventPageCopyWith<TaskEventPage> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskEventPageCopyWith<$Res> {
  factory $TaskEventPageCopyWith(
    TaskEventPage value,
    $Res Function(TaskEventPage) then,
  ) = _$TaskEventPageCopyWithImpl<$Res, TaskEventPage>;
  @useResult
  $Res call({List<TaskEvent> items, String? nextCursor});
}

class _$TaskEventPageCopyWithImpl<$Res, $Val extends TaskEventPage>
    implements $TaskEventPageCopyWith<$Res> {
  _$TaskEventPageCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<TaskEvent>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskEventPageImplCopyWith<$Res>
    implements $TaskEventPageCopyWith<$Res> {
  factory _$$TaskEventPageImplCopyWith(
    _$TaskEventPageImpl value,
    $Res Function(_$TaskEventPageImpl) then,
  ) = __$$TaskEventPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<TaskEvent> items, String? nextCursor});
}

class __$$TaskEventPageImplCopyWithImpl<$Res>
    extends _$TaskEventPageCopyWithImpl<$Res, _$TaskEventPageImpl>
    implements _$$TaskEventPageImplCopyWith<$Res> {
  __$$TaskEventPageImplCopyWithImpl(
    _$TaskEventPageImpl _value,
    $Res Function(_$TaskEventPageImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$TaskEventPageImpl(
        items: null == items ? _value._items : items as List<TaskEvent>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

class _$TaskEventPageImpl implements _TaskEventPage {
  const _$TaskEventPageImpl({
    required final List<TaskEvent> items,
    required this.nextCursor,
  }) : _items = items;

  final List<TaskEvent> _items;
  @override
  List<TaskEvent> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'TaskEventPage(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEventPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEventPageImplCopyWith<_$TaskEventPageImpl> get copyWith =>
      __$$TaskEventPageImplCopyWithImpl<_$TaskEventPageImpl>(this, _$identity);
}

abstract class _TaskEventPage implements TaskEventPage {
  const factory _TaskEventPage({
    required final List<TaskEvent> items,
    required final String? nextCursor,
  }) = _$TaskEventPageImpl;

  @override
  List<TaskEvent> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEventPageImplCopyWith<_$TaskEventPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
