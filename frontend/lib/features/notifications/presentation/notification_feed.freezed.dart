part of 'notification_feed.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$NotificationFeed {
  List<AppNotification> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  int get unreadCount => throw _privateConstructorUsedError;
  bool get loadingMore => throw _privateConstructorUsedError;
  AppException? get error => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationFeedCopyWith<NotificationFeed> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $NotificationFeedCopyWith<$Res> {
  factory $NotificationFeedCopyWith(
    NotificationFeed value,
    $Res Function(NotificationFeed) then,
  ) = _$NotificationFeedCopyWithImpl<$Res, NotificationFeed>;
  @useResult
  $Res call({
    List<AppNotification> items,
    String? nextCursor,
    int unreadCount,
    bool loadingMore,
    AppException? error,
  });
}

class _$NotificationFeedCopyWithImpl<$Res, $Val extends NotificationFeed>
    implements $NotificationFeedCopyWith<$Res> {
  _$NotificationFeedCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? unreadCount = null,
    Object? loadingMore = null,
    Object? error = freezed,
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
            loadingMore: null == loadingMore
                ? _value.loadingMore
                : loadingMore as bool,
            error: freezed == error ? _value.error : error as AppException?,
          )
          as $Val,
    );
  }
}

abstract class _$$NotificationFeedImplCopyWith<$Res>
    implements $NotificationFeedCopyWith<$Res> {
  factory _$$NotificationFeedImplCopyWith(
    _$NotificationFeedImpl value,
    $Res Function(_$NotificationFeedImpl) then,
  ) = __$$NotificationFeedImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<AppNotification> items,
    String? nextCursor,
    int unreadCount,
    bool loadingMore,
    AppException? error,
  });
}

class __$$NotificationFeedImplCopyWithImpl<$Res>
    extends _$NotificationFeedCopyWithImpl<$Res, _$NotificationFeedImpl>
    implements _$$NotificationFeedImplCopyWith<$Res> {
  __$$NotificationFeedImplCopyWithImpl(
    _$NotificationFeedImpl _value,
    $Res Function(_$NotificationFeedImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? unreadCount = null,
    Object? loadingMore = null,
    Object? error = freezed,
  }) {
    return _then(
      _$NotificationFeedImpl(
        items: null == items ? _value._items : items as List<AppNotification>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
        unreadCount: null == unreadCount
            ? _value.unreadCount
            : unreadCount as int,
        loadingMore: null == loadingMore
            ? _value.loadingMore
            : loadingMore as bool,
        error: freezed == error ? _value.error : error as AppException?,
      ),
    );
  }
}

class _$NotificationFeedImpl extends _NotificationFeed {
  const _$NotificationFeedImpl({
    final List<AppNotification> items = const <AppNotification>[],
    this.nextCursor,
    this.unreadCount = 0,
    this.loadingMore = false,
    this.error,
  }) : _items = items,
       super._();

  final List<AppNotification> _items;
  @override
  @JsonKey()
  List<AppNotification> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  @JsonKey()
  final int unreadCount;
  @override
  @JsonKey()
  final bool loadingMore;
  @override
  final AppException? error;

  @override
  String toString() {
    return 'NotificationFeed(items: $items, nextCursor: $nextCursor, unreadCount: $unreadCount, loadingMore: $loadingMore, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationFeedImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.unreadCount, unreadCount) ||
                other.unreadCount == unreadCount) &&
            (identical(other.loadingMore, loadingMore) ||
                other.loadingMore == loadingMore) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    unreadCount,
    loadingMore,
    error,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationFeedImplCopyWith<_$NotificationFeedImpl> get copyWith =>
      __$$NotificationFeedImplCopyWithImpl<_$NotificationFeedImpl>(
        this,
        _$identity,
      );
}

abstract class _NotificationFeed extends NotificationFeed {
  const factory _NotificationFeed({
    final List<AppNotification> items,
    final String? nextCursor,
    final int unreadCount,
    final bool loadingMore,
    final AppException? error,
  }) = _$NotificationFeedImpl;
  const _NotificationFeed._() : super._();

  @override
  List<AppNotification> get items;
  @override
  String? get nextCursor;
  @override
  int get unreadCount;
  @override
  bool get loadingMore;
  @override
  AppException? get error;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationFeedImplCopyWith<_$NotificationFeedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
