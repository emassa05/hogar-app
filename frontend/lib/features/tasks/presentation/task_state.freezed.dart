part of 'task_state.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$TaskListFilters {
  DateTime get selectedDay => throw _privateConstructorUsedError;
  AssigneeFilter get assignee => throw _privateConstructorUsedError;
  Set<TaskStatus> get statuses => throw _privateConstructorUsedError;
  TaskPeriod get period => throw _privateConstructorUsedError;
  String? get categoryKey => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskListFiltersCopyWith<TaskListFilters> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskListFiltersCopyWith<$Res> {
  factory $TaskListFiltersCopyWith(
    TaskListFilters value,
    $Res Function(TaskListFilters) then,
  ) = _$TaskListFiltersCopyWithImpl<$Res, TaskListFilters>;
  @useResult
  $Res call({
    DateTime selectedDay,
    AssigneeFilter assignee,
    Set<TaskStatus> statuses,
    TaskPeriod period,
    String? categoryKey,
  });
}

class _$TaskListFiltersCopyWithImpl<$Res, $Val extends TaskListFilters>
    implements $TaskListFiltersCopyWith<$Res> {
  _$TaskListFiltersCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selectedDay = null,
    Object? assignee = null,
    Object? statuses = null,
    Object? period = null,
    Object? categoryKey = freezed,
  }) {
    return _then(
      _value.copyWith(
            selectedDay: null == selectedDay
                ? _value.selectedDay
                : selectedDay as DateTime,
            assignee: null == assignee
                ? _value.assignee
                : assignee as AssigneeFilter,
            statuses: null == statuses
                ? _value.statuses
                : statuses as Set<TaskStatus>,
            period: null == period ? _value.period : period as TaskPeriod,
            categoryKey: freezed == categoryKey
                ? _value.categoryKey
                : categoryKey as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskListFiltersImplCopyWith<$Res>
    implements $TaskListFiltersCopyWith<$Res> {
  factory _$$TaskListFiltersImplCopyWith(
    _$TaskListFiltersImpl value,
    $Res Function(_$TaskListFiltersImpl) then,
  ) = __$$TaskListFiltersImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    DateTime selectedDay,
    AssigneeFilter assignee,
    Set<TaskStatus> statuses,
    TaskPeriod period,
    String? categoryKey,
  });
}

class __$$TaskListFiltersImplCopyWithImpl<$Res>
    extends _$TaskListFiltersCopyWithImpl<$Res, _$TaskListFiltersImpl>
    implements _$$TaskListFiltersImplCopyWith<$Res> {
  __$$TaskListFiltersImplCopyWithImpl(
    _$TaskListFiltersImpl _value,
    $Res Function(_$TaskListFiltersImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selectedDay = null,
    Object? assignee = null,
    Object? statuses = null,
    Object? period = null,
    Object? categoryKey = freezed,
  }) {
    return _then(
      _$TaskListFiltersImpl(
        selectedDay: null == selectedDay
            ? _value.selectedDay
            : selectedDay as DateTime,
        assignee: null == assignee
            ? _value.assignee
            : assignee as AssigneeFilter,
        statuses: null == statuses
            ? _value._statuses
            : statuses as Set<TaskStatus>,
        period: null == period ? _value.period : period as TaskPeriod,
        categoryKey: freezed == categoryKey
            ? _value.categoryKey
            : categoryKey as String?,
      ),
    );
  }
}

class _$TaskListFiltersImpl extends _TaskListFilters {
  const _$TaskListFiltersImpl({
    required this.selectedDay,
    this.assignee = AssigneeFilter.all,
    final Set<TaskStatus> statuses = defaultTaskStatuses,
    this.period = TaskPeriod.week,
    this.categoryKey,
  }) : _statuses = statuses,
       super._();

  @override
  final DateTime selectedDay;
  @override
  @JsonKey()
  final AssigneeFilter assignee;
  final Set<TaskStatus> _statuses;
  @override
  @JsonKey()
  Set<TaskStatus> get statuses {
    if (_statuses is EqualUnmodifiableSetView) return _statuses;
    return EqualUnmodifiableSetView(_statuses);
  }

  @override
  @JsonKey()
  final TaskPeriod period;
  @override
  final String? categoryKey;

  @override
  String toString() {
    return 'TaskListFilters(selectedDay: $selectedDay, assignee: $assignee, statuses: $statuses, period: $period, categoryKey: $categoryKey)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskListFiltersImpl &&
            (identical(other.selectedDay, selectedDay) ||
                other.selectedDay == selectedDay) &&
            (identical(other.assignee, assignee) ||
                other.assignee == assignee) &&
            const DeepCollectionEquality().equals(other._statuses, _statuses) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.categoryKey, categoryKey) ||
                other.categoryKey == categoryKey));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    selectedDay,
    assignee,
    const DeepCollectionEquality().hash(_statuses),
    period,
    categoryKey,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskListFiltersImplCopyWith<_$TaskListFiltersImpl> get copyWith =>
      __$$TaskListFiltersImplCopyWithImpl<_$TaskListFiltersImpl>(
        this,
        _$identity,
      );
}

abstract class _TaskListFilters extends TaskListFilters {
  const factory _TaskListFilters({
    required final DateTime selectedDay,
    final AssigneeFilter assignee,
    final Set<TaskStatus> statuses,
    final TaskPeriod period,
    final String? categoryKey,
  }) = _$TaskListFiltersImpl;
  const _TaskListFilters._() : super._();

  @override
  DateTime get selectedDay;
  @override
  AssigneeFilter get assignee;
  @override
  Set<TaskStatus> get statuses;
  @override
  TaskPeriod get period;
  @override
  String? get categoryKey;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskListFiltersImplCopyWith<_$TaskListFiltersImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskListData {
  List<HouseholdTask> get overdue => throw _privateConstructorUsedError;
  List<HouseholdTask> get upcoming => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskListDataCopyWith<TaskListData> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskListDataCopyWith<$Res> {
  factory $TaskListDataCopyWith(
    TaskListData value,
    $Res Function(TaskListData) then,
  ) = _$TaskListDataCopyWithImpl<$Res, TaskListData>;
  @useResult
  $Res call({List<HouseholdTask> overdue, List<HouseholdTask> upcoming});
}

class _$TaskListDataCopyWithImpl<$Res, $Val extends TaskListData>
    implements $TaskListDataCopyWith<$Res> {
  _$TaskListDataCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? overdue = null, Object? upcoming = null}) {
    return _then(
      _value.copyWith(
            overdue: null == overdue
                ? _value.overdue
                : overdue as List<HouseholdTask>,
            upcoming: null == upcoming
                ? _value.upcoming
                : upcoming as List<HouseholdTask>,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskListDataImplCopyWith<$Res>
    implements $TaskListDataCopyWith<$Res> {
  factory _$$TaskListDataImplCopyWith(
    _$TaskListDataImpl value,
    $Res Function(_$TaskListDataImpl) then,
  ) = __$$TaskListDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<HouseholdTask> overdue, List<HouseholdTask> upcoming});
}

class __$$TaskListDataImplCopyWithImpl<$Res>
    extends _$TaskListDataCopyWithImpl<$Res, _$TaskListDataImpl>
    implements _$$TaskListDataImplCopyWith<$Res> {
  __$$TaskListDataImplCopyWithImpl(
    _$TaskListDataImpl _value,
    $Res Function(_$TaskListDataImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? overdue = null, Object? upcoming = null}) {
    return _then(
      _$TaskListDataImpl(
        overdue: null == overdue
            ? _value._overdue
            : overdue as List<HouseholdTask>,
        upcoming: null == upcoming
            ? _value._upcoming
            : upcoming as List<HouseholdTask>,
      ),
    );
  }
}

class _$TaskListDataImpl extends _TaskListData {
  const _$TaskListDataImpl({
    required final List<HouseholdTask> overdue,
    required final List<HouseholdTask> upcoming,
  }) : _overdue = overdue,
       _upcoming = upcoming,
       super._();

  final List<HouseholdTask> _overdue;
  @override
  List<HouseholdTask> get overdue {
    if (_overdue is EqualUnmodifiableListView) return _overdue;
    return EqualUnmodifiableListView(_overdue);
  }

  final List<HouseholdTask> _upcoming;
  @override
  List<HouseholdTask> get upcoming {
    if (_upcoming is EqualUnmodifiableListView) return _upcoming;
    return EqualUnmodifiableListView(_upcoming);
  }

  @override
  String toString() {
    return 'TaskListData(overdue: $overdue, upcoming: $upcoming)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskListDataImpl &&
            const DeepCollectionEquality().equals(other._overdue, _overdue) &&
            const DeepCollectionEquality().equals(other._upcoming, _upcoming));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_overdue),
    const DeepCollectionEquality().hash(_upcoming),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskListDataImplCopyWith<_$TaskListDataImpl> get copyWith =>
      __$$TaskListDataImplCopyWithImpl<_$TaskListDataImpl>(this, _$identity);
}

abstract class _TaskListData extends TaskListData {
  const factory _TaskListData({
    required final List<HouseholdTask> overdue,
    required final List<HouseholdTask> upcoming,
  }) = _$TaskListDataImpl;
  const _TaskListData._() : super._();

  @override
  List<HouseholdTask> get overdue;
  @override
  List<HouseholdTask> get upcoming;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskListDataImplCopyWith<_$TaskListDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskActionState {
  bool get busy => throw _privateConstructorUsedError;
  AppException? get error => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskActionStateCopyWith<TaskActionState> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskActionStateCopyWith<$Res> {
  factory $TaskActionStateCopyWith(
    TaskActionState value,
    $Res Function(TaskActionState) then,
  ) = _$TaskActionStateCopyWithImpl<$Res, TaskActionState>;
  @useResult
  $Res call({bool busy, AppException? error});
}

class _$TaskActionStateCopyWithImpl<$Res, $Val extends TaskActionState>
    implements $TaskActionStateCopyWith<$Res> {
  _$TaskActionStateCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? busy = null, Object? error = freezed}) {
    return _then(
      _value.copyWith(
            busy: null == busy ? _value.busy : busy as bool,
            error: freezed == error ? _value.error : error as AppException?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskActionStateImplCopyWith<$Res>
    implements $TaskActionStateCopyWith<$Res> {
  factory _$$TaskActionStateImplCopyWith(
    _$TaskActionStateImpl value,
    $Res Function(_$TaskActionStateImpl) then,
  ) = __$$TaskActionStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({bool busy, AppException? error});
}

class __$$TaskActionStateImplCopyWithImpl<$Res>
    extends _$TaskActionStateCopyWithImpl<$Res, _$TaskActionStateImpl>
    implements _$$TaskActionStateImplCopyWith<$Res> {
  __$$TaskActionStateImplCopyWithImpl(
    _$TaskActionStateImpl _value,
    $Res Function(_$TaskActionStateImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? busy = null, Object? error = freezed}) {
    return _then(
      _$TaskActionStateImpl(
        busy: null == busy ? _value.busy : busy as bool,
        error: freezed == error ? _value.error : error as AppException?,
      ),
    );
  }
}

class _$TaskActionStateImpl implements _TaskActionState {
  const _$TaskActionStateImpl({this.busy = false, this.error});

  @override
  @JsonKey()
  final bool busy;
  @override
  final AppException? error;

  @override
  String toString() {
    return 'TaskActionState(busy: $busy, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskActionStateImpl &&
            (identical(other.busy, busy) || other.busy == busy) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, busy, error);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskActionStateImplCopyWith<_$TaskActionStateImpl> get copyWith =>
      __$$TaskActionStateImplCopyWithImpl<_$TaskActionStateImpl>(
        this,
        _$identity,
      );
}

abstract class _TaskActionState implements TaskActionState {
  const factory _TaskActionState({final bool busy, final AppException? error}) =
      _$TaskActionStateImpl;

  @override
  bool get busy;
  @override
  AppException? get error;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskActionStateImplCopyWith<_$TaskActionStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$TaskEventFeed {
  List<TaskEvent> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get loadingMore => throw _privateConstructorUsedError;
  AppException? get error => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEventFeedCopyWith<TaskEventFeed> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $TaskEventFeedCopyWith<$Res> {
  factory $TaskEventFeedCopyWith(
    TaskEventFeed value,
    $Res Function(TaskEventFeed) then,
  ) = _$TaskEventFeedCopyWithImpl<$Res, TaskEventFeed>;
  @useResult
  $Res call({
    List<TaskEvent> items,
    String? nextCursor,
    bool loadingMore,
    AppException? error,
  });
}

class _$TaskEventFeedCopyWithImpl<$Res, $Val extends TaskEventFeed>
    implements $TaskEventFeedCopyWith<$Res> {
  _$TaskEventFeedCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? loadingMore = null,
    Object? error = freezed,
  }) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<TaskEvent>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
            loadingMore: null == loadingMore
                ? _value.loadingMore
                : loadingMore as bool,
            error: freezed == error ? _value.error : error as AppException?,
          )
          as $Val,
    );
  }
}

abstract class _$$TaskEventFeedImplCopyWith<$Res>
    implements $TaskEventFeedCopyWith<$Res> {
  factory _$$TaskEventFeedImplCopyWith(
    _$TaskEventFeedImpl value,
    $Res Function(_$TaskEventFeedImpl) then,
  ) = __$$TaskEventFeedImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<TaskEvent> items,
    String? nextCursor,
    bool loadingMore,
    AppException? error,
  });
}

class __$$TaskEventFeedImplCopyWithImpl<$Res>
    extends _$TaskEventFeedCopyWithImpl<$Res, _$TaskEventFeedImpl>
    implements _$$TaskEventFeedImplCopyWith<$Res> {
  __$$TaskEventFeedImplCopyWithImpl(
    _$TaskEventFeedImpl _value,
    $Res Function(_$TaskEventFeedImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? loadingMore = null,
    Object? error = freezed,
  }) {
    return _then(
      _$TaskEventFeedImpl(
        items: null == items ? _value._items : items as List<TaskEvent>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
        loadingMore: null == loadingMore
            ? _value.loadingMore
            : loadingMore as bool,
        error: freezed == error ? _value.error : error as AppException?,
      ),
    );
  }
}

class _$TaskEventFeedImpl implements _TaskEventFeed {
  const _$TaskEventFeedImpl({
    required final List<TaskEvent> items,
    required this.nextCursor,
    this.loadingMore = false,
    this.error,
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
  @JsonKey()
  final bool loadingMore;
  @override
  final AppException? error;

  @override
  String toString() {
    return 'TaskEventFeed(items: $items, nextCursor: $nextCursor, loadingMore: $loadingMore, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEventFeedImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.loadingMore, loadingMore) ||
                other.loadingMore == loadingMore) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    loadingMore,
    error,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEventFeedImplCopyWith<_$TaskEventFeedImpl> get copyWith =>
      __$$TaskEventFeedImplCopyWithImpl<_$TaskEventFeedImpl>(this, _$identity);
}

abstract class _TaskEventFeed implements TaskEventFeed {
  const factory _TaskEventFeed({
    required final List<TaskEvent> items,
    required final String? nextCursor,
    final bool loadingMore,
    final AppException? error,
  }) = _$TaskEventFeedImpl;

  @override
  List<TaskEvent> get items;
  @override
  String? get nextCursor;
  @override
  bool get loadingMore;
  @override
  AppException? get error;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEventFeedImplCopyWith<_$TaskEventFeedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
