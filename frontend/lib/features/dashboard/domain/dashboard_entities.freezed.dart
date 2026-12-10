part of 'dashboard_entities.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$DashboardParticipation {
  String get id => throw _privateConstructorUsedError;
  UserReference? get assignee => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardParticipationCopyWith<DashboardParticipation> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardParticipationCopyWith<$Res> {
  factory $DashboardParticipationCopyWith(
    DashboardParticipation value,
    $Res Function(DashboardParticipation) then,
  ) = _$DashboardParticipationCopyWithImpl<$Res, DashboardParticipation>;
  @useResult
  $Res call({String id, UserReference? assignee, TaskStatus status});

  $UserReferenceCopyWith<$Res>? get assignee;
}

class _$DashboardParticipationCopyWithImpl<
  $Res,
  $Val extends DashboardParticipation
>
    implements $DashboardParticipationCopyWith<$Res> {
  _$DashboardParticipationCopyWithImpl(this._value, this._then);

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
                : assignee as UserReference?,
            status: null == status ? _value.status : status as TaskStatus,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res>? get assignee {
    if (_value.assignee == null) {
      return null;
    }

    return $UserReferenceCopyWith<$Res>(_value.assignee!, (value) {
      return _then(_value.copyWith(assignee: value) as $Val);
    });
  }
}

abstract class _$$DashboardParticipationImplCopyWith<$Res>
    implements $DashboardParticipationCopyWith<$Res> {
  factory _$$DashboardParticipationImplCopyWith(
    _$DashboardParticipationImpl value,
    $Res Function(_$DashboardParticipationImpl) then,
  ) = __$$DashboardParticipationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, UserReference? assignee, TaskStatus status});

  @override
  $UserReferenceCopyWith<$Res>? get assignee;
}

class __$$DashboardParticipationImplCopyWithImpl<$Res>
    extends
        _$DashboardParticipationCopyWithImpl<$Res, _$DashboardParticipationImpl>
    implements _$$DashboardParticipationImplCopyWith<$Res> {
  __$$DashboardParticipationImplCopyWithImpl(
    _$DashboardParticipationImpl _value,
    $Res Function(_$DashboardParticipationImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? assignee = freezed,
    Object? status = null,
  }) {
    return _then(
      _$DashboardParticipationImpl(
        id: null == id ? _value.id : id as String,
        assignee: freezed == assignee
            ? _value.assignee
            : assignee as UserReference?,
        status: null == status ? _value.status : status as TaskStatus,
      ),
    );
  }
}

class _$DashboardParticipationImpl implements _DashboardParticipation {
  const _$DashboardParticipationImpl({
    required this.id,
    required this.assignee,
    required this.status,
  });

  @override
  final String id;
  @override
  final UserReference? assignee;
  @override
  final TaskStatus status;

  @override
  String toString() {
    return 'DashboardParticipation(id: $id, assignee: $assignee, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardParticipationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.assignee, assignee) ||
                other.assignee == assignee) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, assignee, status);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardParticipationImplCopyWith<_$DashboardParticipationImpl>
  get copyWith =>
      __$$DashboardParticipationImplCopyWithImpl<_$DashboardParticipationImpl>(
        this,
        _$identity,
      );
}

abstract class _DashboardParticipation implements DashboardParticipation {
  const factory _DashboardParticipation({
    required final String id,
    required final UserReference? assignee,
    required final TaskStatus status,
  }) = _$DashboardParticipationImpl;

  @override
  String get id;
  @override
  UserReference? get assignee;
  @override
  TaskStatus get status;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardParticipationImplCopyWith<_$DashboardParticipationImpl>
  get copyWith => throw _privateConstructorUsedError;
}

mixin _$DashboardTask {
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
  List<DashboardParticipation> get participations =>
      throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardTaskCopyWith<DashboardTask> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardTaskCopyWith<$Res> {
  factory $DashboardTaskCopyWith(
    DashboardTask value,
    $Res Function(DashboardTask) then,
  ) = _$DashboardTaskCopyWithImpl<$Res, DashboardTask>;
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
    List<DashboardParticipation> participations,
  });
}

class _$DashboardTaskCopyWithImpl<$Res, $Val extends DashboardTask>
    implements $DashboardTaskCopyWith<$Res> {
  _$DashboardTaskCopyWithImpl(this._value, this._then);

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
                : participations as List<DashboardParticipation>,
          )
          as $Val,
    );
  }
}

abstract class _$$DashboardTaskImplCopyWith<$Res>
    implements $DashboardTaskCopyWith<$Res> {
  factory _$$DashboardTaskImplCopyWith(
    _$DashboardTaskImpl value,
    $Res Function(_$DashboardTaskImpl) then,
  ) = __$$DashboardTaskImplCopyWithImpl<$Res>;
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
    List<DashboardParticipation> participations,
  });
}

class __$$DashboardTaskImplCopyWithImpl<$Res>
    extends _$DashboardTaskCopyWithImpl<$Res, _$DashboardTaskImpl>
    implements _$$DashboardTaskImplCopyWith<$Res> {
  __$$DashboardTaskImplCopyWithImpl(
    _$DashboardTaskImpl _value,
    $Res Function(_$DashboardTaskImpl) _then,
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
      _$DashboardTaskImpl(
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
            : participations as List<DashboardParticipation>,
      ),
    );
  }
}

class _$DashboardTaskImpl extends _DashboardTask {
  const _$DashboardTaskImpl({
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
    required final List<DashboardParticipation> participations,
  }) : _participations = participations,
       super._();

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
  final List<DashboardParticipation> _participations;
  @override
  List<DashboardParticipation> get participations {
    if (_participations is EqualUnmodifiableListView) return _participations;
    return EqualUnmodifiableListView(_participations);
  }

  @override
  String toString() {
    return 'DashboardTask(id: $id, title: $title, categoryKey: $categoryKey, categoryName: $categoryName, dueDate: $dueDate, dueTime: $dueTime, estimatedDurationMinutes: $estimatedDurationMinutes, kind: $kind, status: $status, origin: $origin, participations: $participations)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardTaskImpl &&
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
  _$$DashboardTaskImplCopyWith<_$DashboardTaskImpl> get copyWith =>
      __$$DashboardTaskImplCopyWithImpl<_$DashboardTaskImpl>(this, _$identity);
}

abstract class _DashboardTask extends DashboardTask {
  const factory _DashboardTask({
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
    required final List<DashboardParticipation> participations,
  }) = _$DashboardTaskImpl;
  const _DashboardTask._() : super._();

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
  List<DashboardParticipation> get participations;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardTaskImplCopyWith<_$DashboardTaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$Dashboard {
  HouseholdSummary get household => throw _privateConstructorUsedError;
  DateTime get weekStart => throw _privateConstructorUsedError;
  DateTime get weekEnd => throw _privateConstructorUsedError;
  int? get capacityPercent => throw _privateConstructorUsedError;
  LoadFigures get planned => throw _privateConstructorUsedError;
  LoadFigures get completed => throw _privateConstructorUsedError;
  List<DashboardTask> get overdue => throw _privateConstructorUsedError;
  List<DashboardTask> get today => throw _privateConstructorUsedError;
  List<DashboardTask> get available => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardCopyWith<Dashboard> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $DashboardCopyWith<$Res> {
  factory $DashboardCopyWith(Dashboard value, $Res Function(Dashboard) then) =
      _$DashboardCopyWithImpl<$Res, Dashboard>;
  @useResult
  $Res call({
    HouseholdSummary household,
    DateTime weekStart,
    DateTime weekEnd,
    int? capacityPercent,
    LoadFigures planned,
    LoadFigures completed,
    List<DashboardTask> overdue,
    List<DashboardTask> today,
    List<DashboardTask> available,
  });

  $HouseholdSummaryCopyWith<$Res> get household;
  $LoadFiguresCopyWith<$Res> get planned;
  $LoadFiguresCopyWith<$Res> get completed;
}

class _$DashboardCopyWithImpl<$Res, $Val extends Dashboard>
    implements $DashboardCopyWith<$Res> {
  _$DashboardCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? weekStart = null,
    Object? weekEnd = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? overdue = null,
    Object? today = null,
    Object? available = null,
  }) {
    return _then(
      _value.copyWith(
            household: null == household
                ? _value.household
                : household as HouseholdSummary,
            weekStart: null == weekStart
                ? _value.weekStart
                : weekStart as DateTime,
            weekEnd: null == weekEnd ? _value.weekEnd : weekEnd as DateTime,
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
            planned: null == planned ? _value.planned : planned as LoadFigures,
            completed: null == completed
                ? _value.completed
                : completed as LoadFigures,
            overdue: null == overdue
                ? _value.overdue
                : overdue as List<DashboardTask>,
            today: null == today ? _value.today : today as List<DashboardTask>,
            available: null == available
                ? _value.available
                : available as List<DashboardTask>,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $HouseholdSummaryCopyWith<$Res> get household {
    return $HouseholdSummaryCopyWith<$Res>(_value.household, (value) {
      return _then(_value.copyWith(household: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get planned {
    return $LoadFiguresCopyWith<$Res>(_value.planned, (value) {
      return _then(_value.copyWith(planned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get completed {
    return $LoadFiguresCopyWith<$Res>(_value.completed, (value) {
      return _then(_value.copyWith(completed: value) as $Val);
    });
  }
}

abstract class _$$DashboardImplCopyWith<$Res>
    implements $DashboardCopyWith<$Res> {
  factory _$$DashboardImplCopyWith(
    _$DashboardImpl value,
    $Res Function(_$DashboardImpl) then,
  ) = __$$DashboardImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    HouseholdSummary household,
    DateTime weekStart,
    DateTime weekEnd,
    int? capacityPercent,
    LoadFigures planned,
    LoadFigures completed,
    List<DashboardTask> overdue,
    List<DashboardTask> today,
    List<DashboardTask> available,
  });

  @override
  $HouseholdSummaryCopyWith<$Res> get household;
  @override
  $LoadFiguresCopyWith<$Res> get planned;
  @override
  $LoadFiguresCopyWith<$Res> get completed;
}

class __$$DashboardImplCopyWithImpl<$Res>
    extends _$DashboardCopyWithImpl<$Res, _$DashboardImpl>
    implements _$$DashboardImplCopyWith<$Res> {
  __$$DashboardImplCopyWithImpl(
    _$DashboardImpl _value,
    $Res Function(_$DashboardImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? household = null,
    Object? weekStart = null,
    Object? weekEnd = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? overdue = null,
    Object? today = null,
    Object? available = null,
  }) {
    return _then(
      _$DashboardImpl(
        household: null == household
            ? _value.household
            : household as HouseholdSummary,
        weekStart: null == weekStart ? _value.weekStart : weekStart as DateTime,
        weekEnd: null == weekEnd ? _value.weekEnd : weekEnd as DateTime,
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
        planned: null == planned ? _value.planned : planned as LoadFigures,
        completed: null == completed
            ? _value.completed
            : completed as LoadFigures,
        overdue: null == overdue
            ? _value._overdue
            : overdue as List<DashboardTask>,
        today: null == today ? _value._today : today as List<DashboardTask>,
        available: null == available
            ? _value._available
            : available as List<DashboardTask>,
      ),
    );
  }
}

class _$DashboardImpl extends _Dashboard {
  const _$DashboardImpl({
    required this.household,
    required this.weekStart,
    required this.weekEnd,
    required this.capacityPercent,
    required this.planned,
    required this.completed,
    required final List<DashboardTask> overdue,
    required final List<DashboardTask> today,
    required final List<DashboardTask> available,
  }) : _overdue = overdue,
       _today = today,
       _available = available,
       super._();

  @override
  final HouseholdSummary household;
  @override
  final DateTime weekStart;
  @override
  final DateTime weekEnd;
  @override
  final int? capacityPercent;
  @override
  final LoadFigures planned;
  @override
  final LoadFigures completed;
  final List<DashboardTask> _overdue;
  @override
  List<DashboardTask> get overdue {
    if (_overdue is EqualUnmodifiableListView) return _overdue;
    return EqualUnmodifiableListView(_overdue);
  }

  final List<DashboardTask> _today;
  @override
  List<DashboardTask> get today {
    if (_today is EqualUnmodifiableListView) return _today;
    return EqualUnmodifiableListView(_today);
  }

  final List<DashboardTask> _available;
  @override
  List<DashboardTask> get available {
    if (_available is EqualUnmodifiableListView) return _available;
    return EqualUnmodifiableListView(_available);
  }

  @override
  String toString() {
    return 'Dashboard(household: $household, weekStart: $weekStart, weekEnd: $weekEnd, capacityPercent: $capacityPercent, planned: $planned, completed: $completed, overdue: $overdue, today: $today, available: $available)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardImpl &&
            (identical(other.household, household) ||
                other.household == household) &&
            (identical(other.weekStart, weekStart) ||
                other.weekStart == weekStart) &&
            (identical(other.weekEnd, weekEnd) || other.weekEnd == weekEnd) &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            const DeepCollectionEquality().equals(other._overdue, _overdue) &&
            const DeepCollectionEquality().equals(other._today, _today) &&
            const DeepCollectionEquality().equals(
              other._available,
              _available,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    household,
    weekStart,
    weekEnd,
    capacityPercent,
    planned,
    completed,
    const DeepCollectionEquality().hash(_overdue),
    const DeepCollectionEquality().hash(_today),
    const DeepCollectionEquality().hash(_available),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardImplCopyWith<_$DashboardImpl> get copyWith =>
      __$$DashboardImplCopyWithImpl<_$DashboardImpl>(this, _$identity);
}

abstract class _Dashboard extends Dashboard {
  const factory _Dashboard({
    required final HouseholdSummary household,
    required final DateTime weekStart,
    required final DateTime weekEnd,
    required final int? capacityPercent,
    required final LoadFigures planned,
    required final LoadFigures completed,
    required final List<DashboardTask> overdue,
    required final List<DashboardTask> today,
    required final List<DashboardTask> available,
  }) = _$DashboardImpl;
  const _Dashboard._() : super._();

  @override
  HouseholdSummary get household;
  @override
  DateTime get weekStart;
  @override
  DateTime get weekEnd;
  @override
  int? get capacityPercent;
  @override
  LoadFigures get planned;
  @override
  LoadFigures get completed;
  @override
  List<DashboardTask> get overdue;
  @override
  List<DashboardTask> get today;
  @override
  List<DashboardTask> get available;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardImplCopyWith<_$DashboardImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
