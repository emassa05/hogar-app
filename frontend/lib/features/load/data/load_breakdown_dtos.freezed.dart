part of 'load_breakdown_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LoadBreakdownItemDto _$LoadBreakdownItemDtoFromJson(Map<String, dynamic> json) {
  return _LoadBreakdownItemDto.fromJson(json);
}

mixin _$LoadBreakdownItemDto {
  String get taskId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get durationMinutes => throw _privateConstructorUsedError;
  int get effort => throw _privateConstructorUsedError;
  int get mentalLoad => throw _privateConstructorUsedError;
  double get loadShare => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadBreakdownItemDtoCopyWith<LoadBreakdownItemDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadBreakdownItemDtoCopyWith<$Res> {
  factory $LoadBreakdownItemDtoCopyWith(
    LoadBreakdownItemDto value,
    $Res Function(LoadBreakdownItemDto) then,
  ) = _$LoadBreakdownItemDtoCopyWithImpl<$Res, LoadBreakdownItemDto>;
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

class _$LoadBreakdownItemDtoCopyWithImpl<
  $Res,
  $Val extends LoadBreakdownItemDto
>
    implements $LoadBreakdownItemDtoCopyWith<$Res> {
  _$LoadBreakdownItemDtoCopyWithImpl(this._value, this._then);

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

abstract class _$$LoadBreakdownItemDtoImplCopyWith<$Res>
    implements $LoadBreakdownItemDtoCopyWith<$Res> {
  factory _$$LoadBreakdownItemDtoImplCopyWith(
    _$LoadBreakdownItemDtoImpl value,
    $Res Function(_$LoadBreakdownItemDtoImpl) then,
  ) = __$$LoadBreakdownItemDtoImplCopyWithImpl<$Res>;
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

class __$$LoadBreakdownItemDtoImplCopyWithImpl<$Res>
    extends _$LoadBreakdownItemDtoCopyWithImpl<$Res, _$LoadBreakdownItemDtoImpl>
    implements _$$LoadBreakdownItemDtoImplCopyWith<$Res> {
  __$$LoadBreakdownItemDtoImplCopyWithImpl(
    _$LoadBreakdownItemDtoImpl _value,
    $Res Function(_$LoadBreakdownItemDtoImpl) _then,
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
      _$LoadBreakdownItemDtoImpl(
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

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadBreakdownItemDtoImpl extends _LoadBreakdownItemDto {
  const _$LoadBreakdownItemDtoImpl({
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

  factory _$LoadBreakdownItemDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadBreakdownItemDtoImplFromJson(json);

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
    return 'LoadBreakdownItemDto(taskId: $taskId, title: $title, categoryName: $categoryName, date: $date, durationMinutes: $durationMinutes, effort: $effort, mentalLoad: $mentalLoad, loadShare: $loadShare, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadBreakdownItemDtoImpl &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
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
  _$$LoadBreakdownItemDtoImplCopyWith<_$LoadBreakdownItemDtoImpl>
  get copyWith =>
      __$$LoadBreakdownItemDtoImplCopyWithImpl<_$LoadBreakdownItemDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadBreakdownItemDtoImplToJson(this);
  }
}

abstract class _LoadBreakdownItemDto extends LoadBreakdownItemDto {
  const factory _LoadBreakdownItemDto({
    required final String taskId,
    required final String title,
    required final String categoryName,
    required final DateTime date,
    required final double durationMinutes,
    required final int effort,
    required final int mentalLoad,
    required final double loadShare,
    required final TaskPriority priority,
  }) = _$LoadBreakdownItemDtoImpl;
  const _LoadBreakdownItemDto._() : super._();

  factory _LoadBreakdownItemDto.fromJson(Map<String, dynamic> json) =
      _$LoadBreakdownItemDtoImpl.fromJson;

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
  _$$LoadBreakdownItemDtoImplCopyWith<_$LoadBreakdownItemDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}

MemberLoadBreakdownDto _$MemberLoadBreakdownDtoFromJson(
  Map<String, dynamic> json,
) {
  return _MemberLoadBreakdownDto.fromJson(json);
}

mixin _$MemberLoadBreakdownDto {
  UserReferenceDto get member => throw _privateConstructorUsedError;
  List<LoadBreakdownItemDto> get items => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberLoadBreakdownDtoCopyWith<MemberLoadBreakdownDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberLoadBreakdownDtoCopyWith<$Res> {
  factory $MemberLoadBreakdownDtoCopyWith(
    MemberLoadBreakdownDto value,
    $Res Function(MemberLoadBreakdownDto) then,
  ) = _$MemberLoadBreakdownDtoCopyWithImpl<$Res, MemberLoadBreakdownDto>;
  @useResult
  $Res call({UserReferenceDto member, List<LoadBreakdownItemDto> items});

  $UserReferenceDtoCopyWith<$Res> get member;
}

class _$MemberLoadBreakdownDtoCopyWithImpl<
  $Res,
  $Val extends MemberLoadBreakdownDto
>
    implements $MemberLoadBreakdownDtoCopyWith<$Res> {
  _$MemberLoadBreakdownDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? member = null, Object? items = null}) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReferenceDto,
            items: null == items
                ? _value.items
                : items as List<LoadBreakdownItemDto>,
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

abstract class _$$MemberLoadBreakdownDtoImplCopyWith<$Res>
    implements $MemberLoadBreakdownDtoCopyWith<$Res> {
  factory _$$MemberLoadBreakdownDtoImplCopyWith(
    _$MemberLoadBreakdownDtoImpl value,
    $Res Function(_$MemberLoadBreakdownDtoImpl) then,
  ) = __$$MemberLoadBreakdownDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({UserReferenceDto member, List<LoadBreakdownItemDto> items});

  @override
  $UserReferenceDtoCopyWith<$Res> get member;
}

class __$$MemberLoadBreakdownDtoImplCopyWithImpl<$Res>
    extends
        _$MemberLoadBreakdownDtoCopyWithImpl<$Res, _$MemberLoadBreakdownDtoImpl>
    implements _$$MemberLoadBreakdownDtoImplCopyWith<$Res> {
  __$$MemberLoadBreakdownDtoImplCopyWithImpl(
    _$MemberLoadBreakdownDtoImpl _value,
    $Res Function(_$MemberLoadBreakdownDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? member = null, Object? items = null}) {
    return _then(
      _$MemberLoadBreakdownDtoImpl(
        member: null == member ? _value.member : member as UserReferenceDto,
        items: null == items
            ? _value._items
            : items as List<LoadBreakdownItemDto>,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$MemberLoadBreakdownDtoImpl extends _MemberLoadBreakdownDto {
  const _$MemberLoadBreakdownDtoImpl({
    required this.member,
    required final List<LoadBreakdownItemDto> items,
  }) : _items = items,
       super._();

  factory _$MemberLoadBreakdownDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemberLoadBreakdownDtoImplFromJson(json);

  @override
  final UserReferenceDto member;
  final List<LoadBreakdownItemDto> _items;
  @override
  List<LoadBreakdownItemDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'MemberLoadBreakdownDto(member: $member, items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberLoadBreakdownDtoImpl &&
            (identical(other.member, member) || other.member == member) &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    const DeepCollectionEquality().hash(_items),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberLoadBreakdownDtoImplCopyWith<_$MemberLoadBreakdownDtoImpl>
  get copyWith =>
      __$$MemberLoadBreakdownDtoImplCopyWithImpl<_$MemberLoadBreakdownDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$MemberLoadBreakdownDtoImplToJson(this);
  }
}

abstract class _MemberLoadBreakdownDto extends MemberLoadBreakdownDto {
  const factory _MemberLoadBreakdownDto({
    required final UserReferenceDto member,
    required final List<LoadBreakdownItemDto> items,
  }) = _$MemberLoadBreakdownDtoImpl;
  const _MemberLoadBreakdownDto._() : super._();

  factory _MemberLoadBreakdownDto.fromJson(Map<String, dynamic> json) =
      _$MemberLoadBreakdownDtoImpl.fromJson;

  @override
  UserReferenceDto get member;
  @override
  List<LoadBreakdownItemDto> get items;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberLoadBreakdownDtoImplCopyWith<_$MemberLoadBreakdownDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}
