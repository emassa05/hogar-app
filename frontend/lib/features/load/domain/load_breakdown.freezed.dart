part of 'load_breakdown.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$LoadBreakdownItem {
  String get taskId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get durationMinutes => throw _privateConstructorUsedError;
  int get effort => throw _privateConstructorUsedError;
  int get mentalLoad => throw _privateConstructorUsedError;
  double get loadShare => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadBreakdownItemCopyWith<LoadBreakdownItem> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadBreakdownItemCopyWith<$Res> {
  factory $LoadBreakdownItemCopyWith(
    LoadBreakdownItem value,
    $Res Function(LoadBreakdownItem) then,
  ) = _$LoadBreakdownItemCopyWithImpl<$Res, LoadBreakdownItem>;
  @useResult
  $Res call({
    String taskId,
    String title,
    String categoryName,
    DateTime date,
    double durationMinutes,
    int effort,
    int mentalLoad,
    double loadShare,
    TaskPriority priority,
  });
}

class _$LoadBreakdownItemCopyWithImpl<$Res, $Val extends LoadBreakdownItem>
    implements $LoadBreakdownItemCopyWith<$Res> {
  _$LoadBreakdownItemCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? title = null,
    Object? categoryName = null,
    Object? date = null,
    Object? durationMinutes = null,
    Object? effort = null,
    Object? mentalLoad = null,
    Object? loadShare = null,
    Object? priority = null,
  }) {
    return _then(
      _value.copyWith(
            taskId: null == taskId ? _value.taskId : taskId as String,
            title: null == title ? _value.title : title as String,
            categoryName: null == categoryName
                ? _value.categoryName
                : categoryName as String,
            date: null == date ? _value.date : date as DateTime,
            durationMinutes: null == durationMinutes
                ? _value.durationMinutes
                : durationMinutes as double,
            effort: null == effort ? _value.effort : effort as int,
            mentalLoad: null == mentalLoad
                ? _value.mentalLoad
                : mentalLoad as int,
            loadShare: null == loadShare
                ? _value.loadShare
                : loadShare as double,
            priority: null == priority
                ? _value.priority
                : priority as TaskPriority,
          )
          as $Val,
    );
  }
}

abstract class _$$LoadBreakdownItemImplCopyWith<$Res>
    implements $LoadBreakdownItemCopyWith<$Res> {
  factory _$$LoadBreakdownItemImplCopyWith(
    _$LoadBreakdownItemImpl value,
    $Res Function(_$LoadBreakdownItemImpl) then,
  ) = __$$LoadBreakdownItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String taskId,
    String title,
    String categoryName,
    DateTime date,
    double durationMinutes,
    int effort,
    int mentalLoad,
    double loadShare,
    TaskPriority priority,
  });
}

class __$$LoadBreakdownItemImplCopyWithImpl<$Res>
    extends _$LoadBreakdownItemCopyWithImpl<$Res, _$LoadBreakdownItemImpl>
    implements _$$LoadBreakdownItemImplCopyWith<$Res> {
  __$$LoadBreakdownItemImplCopyWithImpl(
    _$LoadBreakdownItemImpl _value,
    $Res Function(_$LoadBreakdownItemImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? title = null,
    Object? categoryName = null,
    Object? date = null,
    Object? durationMinutes = null,
    Object? effort = null,
    Object? mentalLoad = null,
    Object? loadShare = null,
    Object? priority = null,
  }) {
    return _then(
      _$LoadBreakdownItemImpl(
        taskId: null == taskId ? _value.taskId : taskId as String,
        title: null == title ? _value.title : title as String,
        categoryName: null == categoryName
            ? _value.categoryName
            : categoryName as String,
        date: null == date ? _value.date : date as DateTime,
        durationMinutes: null == durationMinutes
            ? _value.durationMinutes
            : durationMinutes as double,
        effort: null == effort ? _value.effort : effort as int,
        mentalLoad: null == mentalLoad ? _value.mentalLoad : mentalLoad as int,
        loadShare: null == loadShare ? _value.loadShare : loadShare as double,
        priority: null == priority ? _value.priority : priority as TaskPriority,
      ),
    );
  }
}

class _$LoadBreakdownItemImpl extends _LoadBreakdownItem {
  const _$LoadBreakdownItemImpl({
    required this.taskId,
    required this.title,
    required this.categoryName,
    required this.date,
    required this.durationMinutes,
    required this.effort,
    required this.mentalLoad,
    required this.loadShare,
    required this.priority,
  }) : super._();

  @override
  final String taskId;
  @override
  final String title;
  @override
  final String categoryName;
  @override
  final DateTime date;
  @override
  final double durationMinutes;
  @override
  final int effort;
  @override
  final int mentalLoad;
  @override
  final double loadShare;
  @override
  final TaskPriority priority;

  @override
  String toString() {
    return 'LoadBreakdownItem(taskId: $taskId, title: $title, categoryName: $categoryName, date: $date, durationMinutes: $durationMinutes, effort: $effort, mentalLoad: $mentalLoad, loadShare: $loadShare, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadBreakdownItemImpl &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.effort, effort) || other.effort == effort) &&
            (identical(other.mentalLoad, mentalLoad) ||
                other.mentalLoad == mentalLoad) &&
            (identical(other.loadShare, loadShare) ||
                other.loadShare == loadShare) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    taskId,
    title,
    categoryName,
    date,
    durationMinutes,
    effort,
    mentalLoad,
    loadShare,
    priority,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadBreakdownItemImplCopyWith<_$LoadBreakdownItemImpl> get copyWith =>
      __$$LoadBreakdownItemImplCopyWithImpl<_$LoadBreakdownItemImpl>(
        this,
        _$identity,
      );
}

abstract class _LoadBreakdownItem extends LoadBreakdownItem {
  const factory _LoadBreakdownItem({
    required final String taskId,
    required final String title,
    required final String categoryName,
    required final DateTime date,
    required final double durationMinutes,
    required final int effort,
    required final int mentalLoad,
    required final double loadShare,
    required final TaskPriority priority,
  }) = _$LoadBreakdownItemImpl;
  const _LoadBreakdownItem._() : super._();

  @override
  String get taskId;
  @override
  String get title;
  @override
  String get categoryName;
  @override
  DateTime get date;
  @override
  double get durationMinutes;
  @override
  int get effort;
  @override
  int get mentalLoad;
  @override
  double get loadShare;
  @override
  TaskPriority get priority;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadBreakdownItemImplCopyWith<_$LoadBreakdownItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$MemberLoadBreakdown {
  UserReference get member => throw _privateConstructorUsedError;
  List<LoadBreakdownItem> get items => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberLoadBreakdownCopyWith<MemberLoadBreakdown> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberLoadBreakdownCopyWith<$Res> {
  factory $MemberLoadBreakdownCopyWith(
    MemberLoadBreakdown value,
    $Res Function(MemberLoadBreakdown) then,
  ) = _$MemberLoadBreakdownCopyWithImpl<$Res, MemberLoadBreakdown>;
  @useResult
  $Res call({UserReference member, List<LoadBreakdownItem> items});

  $UserReferenceCopyWith<$Res> get member;
}

class _$MemberLoadBreakdownCopyWithImpl<$Res, $Val extends MemberLoadBreakdown>
    implements $MemberLoadBreakdownCopyWith<$Res> {
  _$MemberLoadBreakdownCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? member = null, Object? items = null}) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReference,
            items: null == items
                ? _value.items
                : items as List<LoadBreakdownItem>,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res> get member {
    return $UserReferenceCopyWith<$Res>(_value.member, (value) {
      return _then(_value.copyWith(member: value) as $Val);
    });
  }
}

abstract class _$$MemberLoadBreakdownImplCopyWith<$Res>
    implements $MemberLoadBreakdownCopyWith<$Res> {
  factory _$$MemberLoadBreakdownImplCopyWith(
    _$MemberLoadBreakdownImpl value,
    $Res Function(_$MemberLoadBreakdownImpl) then,
  ) = __$$MemberLoadBreakdownImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserReference member, List<LoadBreakdownItem> items});

  @override
  $UserReferenceCopyWith<$Res> get member;
}

class __$$MemberLoadBreakdownImplCopyWithImpl<$Res>
    extends _$MemberLoadBreakdownCopyWithImpl<$Res, _$MemberLoadBreakdownImpl>
    implements _$$MemberLoadBreakdownImplCopyWith<$Res> {
  __$$MemberLoadBreakdownImplCopyWithImpl(
    _$MemberLoadBreakdownImpl _value,
    $Res Function(_$MemberLoadBreakdownImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? member = null, Object? items = null}) {
    return _then(
      _$MemberLoadBreakdownImpl(
        member: null == member ? _value.member : member as UserReference,
        items: null == items ? _value._items : items as List<LoadBreakdownItem>,
      ),
    );
  }
}

class _$MemberLoadBreakdownImpl extends _MemberLoadBreakdown {
  const _$MemberLoadBreakdownImpl({
    required this.member,
    required final List<LoadBreakdownItem> items,
  }) : _items = items,
       super._();

  @override
  final UserReference member;
  final List<LoadBreakdownItem> _items;
  @override
  List<LoadBreakdownItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'MemberLoadBreakdown(member: $member, items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberLoadBreakdownImpl &&
            (identical(other.member, member) || other.member == member) &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    const DeepCollectionEquality().hash(_items),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberLoadBreakdownImplCopyWith<_$MemberLoadBreakdownImpl> get copyWith =>
      __$$MemberLoadBreakdownImplCopyWithImpl<_$MemberLoadBreakdownImpl>(
        this,
        _$identity,
      );
}

abstract class _MemberLoadBreakdown extends MemberLoadBreakdown {
  const factory _MemberLoadBreakdown({
    required final UserReference member,
    required final List<LoadBreakdownItem> items,
  }) = _$MemberLoadBreakdownImpl;
  const _MemberLoadBreakdown._() : super._();

  @override
  UserReference get member;
  @override
  List<LoadBreakdownItem> get items;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberLoadBreakdownImplCopyWith<_$MemberLoadBreakdownImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
