part of 'notification_dtos.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

NotificationDto _$NotificationDtoFromJson(Map<String, dynamic> json) {
  return _NotificationDto.fromJson(json);
}

mixin _$NotificationDto {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: NotificationType.unknown)
  NotificationType get type => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;
  Map<String, Object?> get data => throw _privateConstructorUsedError;
  DateTime? get readAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationDtoCopyWith<NotificationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $NotificationDtoCopyWith<$Res> {
  factory $NotificationDtoCopyWith(
    NotificationDto value,
    $Res Function(NotificationDto) then,
  ) = _$NotificationDtoCopyWithImpl<$Res, NotificationDto>;
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: NotificationType.unknown) NotificationType type,
    String householdId,
    String title,
    String body,
    Map<String, Object?> data,
    DateTime? readAt,
    DateTime createdAt,
  });
}

class _$NotificationDtoCopyWithImpl<$Res, $Val extends NotificationDto>
    implements $NotificationDtoCopyWith<$Res> {
  _$NotificationDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? householdId = null,
    Object? title = null,
    Object? body = null,
    Object? data = null,
    Object? readAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            type: null == type ? _value.type : type as NotificationType,
            householdId: null == householdId
                ? _value.householdId
                : householdId as String,
            title: null == title ? _value.title : title as String,
            body: null == body ? _value.body : body as String,
            data: null == data ? _value.data : data as Map<String, Object?>,
            readAt: freezed == readAt ? _value.readAt : readAt as DateTime?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt as DateTime,
          )
          as $Val,
    );
  }
}

abstract class _$$NotificationDtoImplCopyWith<$Res>
    implements $NotificationDtoCopyWith<$Res> {
  factory _$$NotificationDtoImplCopyWith(
    _$NotificationDtoImpl value,
    $Res Function(_$NotificationDtoImpl) then,
  ) = __$$NotificationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: NotificationType.unknown) NotificationType type,
    String householdId,
    String title,
    String body,
    Map<String, Object?> data,
    DateTime? readAt,
    DateTime createdAt,
  });
}

class __$$NotificationDtoImplCopyWithImpl<$Res>
    extends _$NotificationDtoCopyWithImpl<$Res, _$NotificationDtoImpl>
    implements _$$NotificationDtoImplCopyWith<$Res> {
  __$$NotificationDtoImplCopyWithImpl(
    _$NotificationDtoImpl _value,
    $Res Function(_$NotificationDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? householdId = null,
    Object? title = null,
    Object? body = null,
    Object? data = null,
    Object? readAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$NotificationDtoImpl(
        id: null == id ? _value.id : id as String,
        type: null == type ? _value.type : type as NotificationType,
        householdId: null == householdId
            ? _value.householdId
            : householdId as String,
        title: null == title ? _value.title : title as String,
        body: null == body ? _value.body : body as String,
        data: null == data ? _value._data : data as Map<String, Object?>,
        readAt: freezed == readAt ? _value.readAt : readAt as DateTime?,
        createdAt: null == createdAt ? _value.createdAt : createdAt as DateTime,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$NotificationDtoImpl extends _NotificationDto {
  const _$NotificationDtoImpl({
    required this.id,
    @JsonKey(unknownEnumValue: NotificationType.unknown) required this.type,
    required this.householdId,
    required this.title,
    required this.body,
    required final Map<String, Object?> data,
    required this.readAt,
    required this.createdAt,
  }) : _data = data,
       super._();

  factory _$NotificationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationDtoImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(unknownEnumValue: NotificationType.unknown)
  final NotificationType type;
  @override
  final String householdId;
  @override
  final String title;
  @override
  final String body;
  final Map<String, Object?> _data;
  @override
  Map<String, Object?> get data {
    if (_data is EqualUnmodifiableMapView) return _data;
    return EqualUnmodifiableMapView(_data);
  }

  @override
  final DateTime? readAt;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'NotificationDto(id: $id, type: $type, householdId: $householdId, title: $title, body: $body, data: $data, readAt: $readAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.householdId, householdId) ||
                other.householdId == householdId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.readAt, readAt) || other.readAt == readAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    householdId,
    title,
    body,
    const DeepCollectionEquality().hash(_data),
    readAt,
    createdAt,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationDtoImplCopyWith<_$NotificationDtoImpl> get copyWith =>
      __$$NotificationDtoImplCopyWithImpl<_$NotificationDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationDtoImplToJson(this);
  }
}

abstract class _NotificationDto extends NotificationDto {
  const factory _NotificationDto({
    required final String id,
    @JsonKey(unknownEnumValue: NotificationType.unknown)
    required final NotificationType type,
    required final String householdId,
    required final String title,
    required final String body,
    required final Map<String, Object?> data,
    required final DateTime? readAt,
    required final DateTime createdAt,
  }) = _$NotificationDtoImpl;
  const _NotificationDto._() : super._();

  factory _NotificationDto.fromJson(Map<String, dynamic> json) =
      _$NotificationDtoImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(unknownEnumValue: NotificationType.unknown)
  NotificationType get type;
  @override
  String get householdId;
  @override
  String get title;
  @override
  String get body;
  @override
  Map<String, Object?> get data;
  @override
  DateTime? get readAt;
  @override
  DateTime get createdAt;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationDtoImplCopyWith<_$NotificationDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationPageDto _$NotificationPageDtoFromJson(Map<String, dynamic> json) {
  return _NotificationPageDto.fromJson(json);
}

mixin _$NotificationPageDto {
  List<NotificationDto> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  int get unreadCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationPageDtoCopyWith<NotificationPageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $NotificationPageDtoCopyWith<$Res> {
  factory $NotificationPageDtoCopyWith(
    NotificationPageDto value,
    $Res Function(NotificationPageDto) then,
  ) = _$NotificationPageDtoCopyWithImpl<$Res, NotificationPageDto>;
  @useResult
  $Res call({List<NotificationDto> items, String? nextCursor, int unreadCount});
}

class _$NotificationPageDtoCopyWithImpl<$Res, $Val extends NotificationPageDto>
    implements $NotificationPageDtoCopyWith<$Res> {
  _$NotificationPageDtoCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? unreadCount = null,
  }) {
    return _then(
      _value.copyWith(
            items: null == items
                ? _value.items
                : items as List<NotificationDto>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
            unreadCount: null == unreadCount
                ? _value.unreadCount
                : unreadCount as int,
          )
          as $Val,
    );
  }
}

abstract class _$$NotificationPageDtoImplCopyWith<$Res>
    implements $NotificationPageDtoCopyWith<$Res> {
  factory _$$NotificationPageDtoImplCopyWith(
    _$NotificationPageDtoImpl value,
    $Res Function(_$NotificationPageDtoImpl) then,
  ) = __$$NotificationPageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<NotificationDto> items, String? nextCursor, int unreadCount});
}

class __$$NotificationPageDtoImplCopyWithImpl<$Res>
    extends _$NotificationPageDtoCopyWithImpl<$Res, _$NotificationPageDtoImpl>
    implements _$$NotificationPageDtoImplCopyWith<$Res> {
  __$$NotificationPageDtoImplCopyWithImpl(
    _$NotificationPageDtoImpl _value,
    $Res Function(_$NotificationPageDtoImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? unreadCount = null,
  }) {
    return _then(
      _$NotificationPageDtoImpl(
        items: null == items ? _value._items : items as List<NotificationDto>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
        unreadCount: null == unreadCount
            ? _value.unreadCount
            : unreadCount as int,
      ),
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class _$NotificationPageDtoImpl extends _NotificationPageDto {
  const _$NotificationPageDtoImpl({
    required final List<NotificationDto> items,
    required this.nextCursor,
    required this.unreadCount,
  }) : _items = items,
       super._();

  factory _$NotificationPageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationPageDtoImplFromJson(json);

  final List<NotificationDto> _items;
  @override
  List<NotificationDto> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  final int unreadCount;

  @override
  String toString() {
    return 'NotificationPageDto(items: $items, nextCursor: $nextCursor, unreadCount: $unreadCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationPageDtoImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.unreadCount, unreadCount) ||
                other.unreadCount == unreadCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    unreadCount,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationPageDtoImplCopyWith<_$NotificationPageDtoImpl> get copyWith =>
      __$$NotificationPageDtoImplCopyWithImpl<_$NotificationPageDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationPageDtoImplToJson(this);
  }
}

abstract class _NotificationPageDto extends NotificationPageDto {
  const factory _NotificationPageDto({
    required final List<NotificationDto> items,
    required final String? nextCursor,
    required final int unreadCount,
  }) = _$NotificationPageDtoImpl;
  const _NotificationPageDto._() : super._();

  factory _NotificationPageDto.fromJson(Map<String, dynamic> json) =
      _$NotificationPageDtoImpl.fromJson;

  @override
  List<NotificationDto> get items;
  @override
  String? get nextCursor;
  @override
  int get unreadCount;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationPageDtoImplCopyWith<_$NotificationPageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
