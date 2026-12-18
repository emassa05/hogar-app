part of 'notification_entities.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$AppNotification {
  String get id => throw _privateConstructorUsedError;
  NotificationType get type => throw _privateConstructorUsedError;
  String get householdId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;
  Map<String, Object?> get data => throw _privateConstructorUsedError;
  DateTime? get readAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppNotificationCopyWith<AppNotification> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $AppNotificationCopyWith<$Res> {
  factory $AppNotificationCopyWith(
    AppNotification value,
    $Res Function(AppNotification) then,
  ) = _$AppNotificationCopyWithImpl<$Res, AppNotification>;
  @useResult
  $Res call({
    String id,
    NotificationType type,
    String householdId,
    String title,
    String body,
    Map<String, Object?> data,
    DateTime? readAt,
    DateTime createdAt,
  });
}

class _$AppNotificationCopyWithImpl<$Res, $Val extends AppNotification>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._value, this._then);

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

abstract class _$$AppNotificationImplCopyWith<$Res>
    implements $AppNotificationCopyWith<$Res> {
  factory _$$AppNotificationImplCopyWith(
    _$AppNotificationImpl value,
    $Res Function(_$AppNotificationImpl) then,
  ) = __$$AppNotificationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    NotificationType type,
    String householdId,
    String title,
    String body,
    Map<String, Object?> data,
    DateTime? readAt,
    DateTime createdAt,
  });
}

class __$$AppNotificationImplCopyWithImpl<$Res>
    extends _$AppNotificationCopyWithImpl<$Res, _$AppNotificationImpl>
    implements _$$AppNotificationImplCopyWith<$Res> {
  __$$AppNotificationImplCopyWithImpl(
    _$AppNotificationImpl _value,
    $Res Function(_$AppNotificationImpl) _then,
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
      _$AppNotificationImpl(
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

class _$AppNotificationImpl extends _AppNotification {
  const _$AppNotificationImpl({
    required this.id,
    required this.type,
    required this.householdId,
    required this.title,
    required this.body,
    required final Map<String, Object?> data,
    required this.readAt,
    required this.createdAt,
  }) : _data = data,
       super._();

  @override
  final String id;
  @override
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
    return 'AppNotification(id: $id, type: $type, householdId: $householdId, title: $title, body: $body, data: $data, readAt: $readAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppNotificationImpl &&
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
  _$$AppNotificationImplCopyWith<_$AppNotificationImpl> get copyWith =>
      __$$AppNotificationImplCopyWithImpl<_$AppNotificationImpl>(
        this,
        _$identity,
      );
}

abstract class _AppNotification extends AppNotification {
  const factory _AppNotification({
    required final String id,
    required final NotificationType type,
    required final String householdId,
    required final String title,
    required final String body,
    required final Map<String, Object?> data,
    required final DateTime? readAt,
    required final DateTime createdAt,
  }) = _$AppNotificationImpl;
  const _AppNotification._() : super._();

  @override
  String get id;
  @override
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
  _$$AppNotificationImplCopyWith<_$AppNotificationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$NotificationPage {
  List<AppNotification> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  int get unreadCount => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationPageCopyWith<NotificationPage> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $NotificationPageCopyWith<$Res> {
  factory $NotificationPageCopyWith(
    NotificationPage value,
    $Res Function(NotificationPage) then,
  ) = _$NotificationPageCopyWithImpl<$Res, NotificationPage>;
  @useResult
  $Res call({List<AppNotification> items, String? nextCursor, int unreadCount});
}

class _$NotificationPageCopyWithImpl<$Res, $Val extends NotificationPage>
    implements $NotificationPageCopyWith<$Res> {
  _$NotificationPageCopyWithImpl(this._value, this._then);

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
                : items as List<AppNotification>,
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

abstract class _$$NotificationPageImplCopyWith<$Res>
    implements $NotificationPageCopyWith<$Res> {
  factory _$$NotificationPageImplCopyWith(
    _$NotificationPageImpl value,
    $Res Function(_$NotificationPageImpl) then,
  ) = __$$NotificationPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<AppNotification> items, String? nextCursor, int unreadCount});
}

class __$$NotificationPageImplCopyWithImpl<$Res>
    extends _$NotificationPageCopyWithImpl<$Res, _$NotificationPageImpl>
    implements _$$NotificationPageImplCopyWith<$Res> {
  __$$NotificationPageImplCopyWithImpl(
    _$NotificationPageImpl _value,
    $Res Function(_$NotificationPageImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? unreadCount = null,
  }) {
    return _then(
      _$NotificationPageImpl(
        items: null == items ? _value._items : items as List<AppNotification>,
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

class _$NotificationPageImpl implements _NotificationPage {
  const _$NotificationPageImpl({
    required final List<AppNotification> items,
    required this.nextCursor,
    required this.unreadCount,
  }) : _items = items;

  final List<AppNotification> _items;
  @override
  List<AppNotification> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  final int unreadCount;

  @override
  String toString() {
    return 'NotificationPage(items: $items, nextCursor: $nextCursor, unreadCount: $unreadCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.unreadCount, unreadCount) ||
                other.unreadCount == unreadCount));
  }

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
  _$$NotificationPageImplCopyWith<_$NotificationPageImpl> get copyWith =>
      __$$NotificationPageImplCopyWithImpl<_$NotificationPageImpl>(
        this,
        _$identity,
      );
}

abstract class _NotificationPage implements NotificationPage {
  const factory _NotificationPage({
    required final List<AppNotification> items,
    required final String? nextCursor,
    required final int unreadCount,
  }) = _$NotificationPageImpl;

  @override
  List<AppNotification> get items;
  @override
  String? get nextCursor;
  @override
  int get unreadCount;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationPageImplCopyWith<_$NotificationPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
