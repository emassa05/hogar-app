part of 'household_event_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

HistoryTaskDto _$HistoryTaskDtoFromJson(Map<String, dynamic> json) {
  return _HistoryTaskDto.fromJson(json);
}

mixin _$HistoryTaskDto {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  bool get isDeleted => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HistoryTaskDtoCopyWith<HistoryTaskDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HistoryTaskDtoCopyWith<$Res> {
  factory $HistoryTaskDtoCopyWith(
    HistoryTaskDto value,
    $Res Function(HistoryTaskDto) then,
  ) = _$HistoryTaskDtoCopyWithImpl<$Res, HistoryTaskDto>;
  @useResult
  $Res call({String id, String title, bool isDeleted});
}

class _$HistoryTaskDtoCopyWithImpl<$Res, $Val extends HistoryTaskDto>
    implements $HistoryTaskDtoCopyWith<$Res> {
  _$HistoryTaskDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? isDeleted = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            title: null == title ? _value.title : title as String,
            isDeleted: null == isDeleted ? _value.isDeleted : isDeleted as bool,
          )
          as $Val,
    );
  }
}

abstract class _$$HistoryTaskDtoImplCopyWith<$Res>
    implements $HistoryTaskDtoCopyWith<$Res> {
  factory _$$HistoryTaskDtoImplCopyWith(
    _$HistoryTaskDtoImpl value,
    $Res Function(_$HistoryTaskDtoImpl) then,
  ) = __$$HistoryTaskDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String title, bool isDeleted});
}

class __$$HistoryTaskDtoImplCopyWithImpl<$Res>
    extends _$HistoryTaskDtoCopyWithImpl<$Res, _$HistoryTaskDtoImpl>
    implements _$$HistoryTaskDtoImplCopyWith<$Res> {
  __$$HistoryTaskDtoImplCopyWithImpl(
    _$HistoryTaskDtoImpl _value,
    $Res Function(_$HistoryTaskDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? isDeleted = null,
  }) {
    return _then(
      _$HistoryTaskDtoImpl(
        id: null == id ? _value.id : id as String,
        title: null == title ? _value.title : title as String,
        isDeleted: null == isDeleted ? _value.isDeleted : isDeleted as bool,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$HistoryTaskDtoImpl implements _HistoryTaskDto {
  const _$HistoryTaskDtoImpl({
    required this.id,
    required this.title,
    required this.isDeleted,
  });

  factory _$HistoryTaskDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$HistoryTaskDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final bool isDeleted;

  @override
  String toString() {
    return 'HistoryTaskDto(id: $id, title: $title, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HistoryTaskDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, isDeleted);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HistoryTaskDtoImplCopyWith<_$HistoryTaskDtoImpl> get copyWith =>
      __$$HistoryTaskDtoImplCopyWithImpl<_$HistoryTaskDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$HistoryTaskDtoImplToJson(this);
  }
}

abstract class _HistoryTaskDto implements HistoryTaskDto {
  const factory _HistoryTaskDto({
    required final String id,
    required final String title,
    required final bool isDeleted,
  }) = _$HistoryTaskDtoImpl;

  factory _HistoryTaskDto.fromJson(Map<String, dynamic> json) =
      _$HistoryTaskDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  bool get isDeleted;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HistoryTaskDtoImplCopyWith<_$HistoryTaskDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HouseholdEventDto _$HouseholdEventDtoFromJson(Map<String, dynamic> json) {
  return _HouseholdEventDto.fromJson(json);
}

mixin _$HouseholdEventDto {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
  HouseholdEventType get type => throw _privateConstructorUsedError;
  UserReferenceDto? get actor => throw _privateConstructorUsedError;
  DateTime get occurredAt => throw _privateConstructorUsedError;
  HistoryTaskDto get task => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdEventDtoCopyWith<HouseholdEventDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HouseholdEventDtoCopyWith<$Res> {
  factory $HouseholdEventDtoCopyWith(
    HouseholdEventDto value,
    $Res Function(HouseholdEventDto) then,
  ) = _$HouseholdEventDtoCopyWithImpl<$Res, HouseholdEventDto>;
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
    HouseholdEventType type,
    UserReferenceDto? actor,
    DateTime occurredAt,
    HistoryTaskDto task,
  });

  $UserReferenceDtoCopyWith<$Res>? get actor;
  $HistoryTaskDtoCopyWith<$Res> get task;
}

class _$HouseholdEventDtoCopyWithImpl<$Res, $Val extends HouseholdEventDto>
    implements $HouseholdEventDtoCopyWith<$Res> {
  _$HouseholdEventDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? task = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            type: null == type ? _value.type : type as HouseholdEventType,
            actor: freezed == actor ? _value.actor : actor as UserReferenceDto?,
            occurredAt: null == occurredAt
                ? _value.occurredAt
                : occurredAt as DateTime,
            task: null == task ? _value.task : task as HistoryTaskDto,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceDtoCopyWith<$Res>? get actor {
    if (_value.actor == null) {
      return null;
    }

    return $UserReferenceDtoCopyWith<$Res>(_value.actor!, (value) {
      return _then(_value.copyWith(actor: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $HistoryTaskDtoCopyWith<$Res> get task {
    return $HistoryTaskDtoCopyWith<$Res>(_value.task, (value) {
      return _then(_value.copyWith(task: value) as $Val);
    });
  }
}

abstract class _$$HouseholdEventDtoImplCopyWith<$Res>
    implements $HouseholdEventDtoCopyWith<$Res> {
  factory _$$HouseholdEventDtoImplCopyWith(
    _$HouseholdEventDtoImpl value,
    $Res Function(_$HouseholdEventDtoImpl) then,
  ) = __$$HouseholdEventDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
    HouseholdEventType type,
    UserReferenceDto? actor,
    DateTime occurredAt,
    HistoryTaskDto task,
  });

  @override
  $UserReferenceDtoCopyWith<$Res>? get actor;
  @override
  $HistoryTaskDtoCopyWith<$Res> get task;
}

class __$$HouseholdEventDtoImplCopyWithImpl<$Res>
    extends _$HouseholdEventDtoCopyWithImpl<$Res, _$HouseholdEventDtoImpl>
    implements _$$HouseholdEventDtoImplCopyWith<$Res> {
  __$$HouseholdEventDtoImplCopyWithImpl(
    _$HouseholdEventDtoImpl _value,
    $Res Function(_$HouseholdEventDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? task = null,
  }) {
    return _then(
      _$HouseholdEventDtoImpl(
        id: null == id ? _value.id : id as String,
        type: null == type ? _value.type : type as HouseholdEventType,
        actor: freezed == actor ? _value.actor : actor as UserReferenceDto?,
        occurredAt: null == occurredAt
            ? _value.occurredAt
            : occurredAt as DateTime,
        task: null == task ? _value.task : task as HistoryTaskDto,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$HouseholdEventDtoImpl extends _HouseholdEventDto {
  const _$HouseholdEventDtoImpl({
    required this.id,
    @JsonKey(unknownEnumValue: HouseholdEventType.unknown) required this.type,
    required this.actor,
    required this.occurredAt,
    required this.task,
  }) : super._();

  factory _$HouseholdEventDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$HouseholdEventDtoImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
  final HouseholdEventType type;
  @override
  final UserReferenceDto? actor;
  @override
  final DateTime occurredAt;
  @override
  final HistoryTaskDto task;

  @override
  String toString() {
    return 'HouseholdEventDto(id: $id, type: $type, actor: $actor, occurredAt: $occurredAt, task: $task)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdEventDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.actor, actor) || other.actor == actor) &&
            (identical(other.occurredAt, occurredAt) ||
                other.occurredAt == occurredAt) &&
            (identical(other.task, task) || other.task == task));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, type, actor, occurredAt, task);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseholdEventDtoImplCopyWith<_$HouseholdEventDtoImpl> get copyWith =>
      __$$HouseholdEventDtoImplCopyWithImpl<_$HouseholdEventDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$HouseholdEventDtoImplToJson(this);
  }
}

abstract class _HouseholdEventDto extends HouseholdEventDto {
  const factory _HouseholdEventDto({
    required final String id,
    @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
    required final HouseholdEventType type,
    required final UserReferenceDto? actor,
    required final DateTime occurredAt,
    required final HistoryTaskDto task,
  }) = _$HouseholdEventDtoImpl;
  const _HouseholdEventDto._() : super._();

  factory _HouseholdEventDto.fromJson(Map<String, dynamic> json) =
      _$HouseholdEventDtoImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(unknownEnumValue: HouseholdEventType.unknown)
  HouseholdEventType get type;
  @override
  UserReferenceDto? get actor;
  @override
  DateTime get occurredAt;
  @override
  HistoryTaskDto get task;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdEventDtoImplCopyWith<_$HouseholdEventDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HouseholdEventPageDto _$HouseholdEventPageDtoFromJson(
  Map<String, dynamic> json,
) {
  return _HouseholdEventPageDto.fromJson(json);
}

mixin _$HouseholdEventPageDto {
  List<HouseholdEventDto> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdEventPageDtoCopyWith<HouseholdEventPageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HouseholdEventPageDtoCopyWith<$Res> {
  factory $HouseholdEventPageDtoCopyWith(
    HouseholdEventPageDto value,
    $Res Function(HouseholdEventPageDto) then,
  ) = _$HouseholdEventPageDtoCopyWithImpl<$Res, HouseholdEventPageDto>;
  @useResult
  $Res call({List<HouseholdEventDto> items, String? nextCursor});
}

class _$HouseholdEventPageDtoCopyWithImpl<
  $Res,
  $Val extends HouseholdEventPageDto
>
    implements $HouseholdEventPageDtoCopyWith<$Res> {
  _$HouseholdEventPageDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items
                ? _value.items
                : items as List<HouseholdEventDto>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$HouseholdEventPageDtoImplCopyWith<$Res>
    implements $HouseholdEventPageDtoCopyWith<$Res> {
  factory _$$HouseholdEventPageDtoImplCopyWith(
    _$HouseholdEventPageDtoImpl value,
    $Res Function(_$HouseholdEventPageDtoImpl) then,
  ) = __$$HouseholdEventPageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<HouseholdEventDto> items, String? nextCursor});
}

class __$$HouseholdEventPageDtoImplCopyWithImpl<$Res>
    extends
        _$HouseholdEventPageDtoCopyWithImpl<$Res, _$HouseholdEventPageDtoImpl>
    implements _$$HouseholdEventPageDtoImplCopyWith<$Res> {
  __$$HouseholdEventPageDtoImplCopyWithImpl(
    _$HouseholdEventPageDtoImpl _value,
    $Res Function(_$HouseholdEventPageDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$HouseholdEventPageDtoImpl(
        items: null == items ? _value._items : items as List<HouseholdEventDto>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$HouseholdEventPageDtoImpl extends _HouseholdEventPageDto {
  const _$HouseholdEventPageDtoImpl({
    required final List<HouseholdEventDto> items,
    required this.nextCursor,
  }) : _items = items,
       super._();

  factory _$HouseholdEventPageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$HouseholdEventPageDtoImplFromJson(json);

  final List<HouseholdEventDto> _items;
  @override
  List<HouseholdEventDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'HouseholdEventPageDto(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdEventPageDtoImpl &&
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
  _$$HouseholdEventPageDtoImplCopyWith<_$HouseholdEventPageDtoImpl>
  get copyWith =>
      __$$HouseholdEventPageDtoImplCopyWithImpl<_$HouseholdEventPageDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$HouseholdEventPageDtoImplToJson(this);
  }
}

abstract class _HouseholdEventPageDto extends HouseholdEventPageDto {
  const factory _HouseholdEventPageDto({
    required final List<HouseholdEventDto> items,
    required final String? nextCursor,
  }) = _$HouseholdEventPageDtoImpl;
  const _HouseholdEventPageDto._() : super._();

  factory _HouseholdEventPageDto.fromJson(Map<String, dynamic> json) =
      _$HouseholdEventPageDtoImpl.fromJson;

  @override
  List<HouseholdEventDto> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdEventPageDtoImplCopyWith<_$HouseholdEventPageDtoImpl>
  get copyWith => throw _privateConstructorUsedError;
}
