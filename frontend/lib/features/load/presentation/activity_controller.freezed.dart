part of 'activity_controller.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$ActivityFeed {
  List<HouseholdEvent> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get loadingMore => throw _privateConstructorUsedError;
  AppException? get error => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $ActivityFeedCopyWith<ActivityFeed> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $ActivityFeedCopyWith<$Res> {
  factory $ActivityFeedCopyWith(
    ActivityFeed value,
    $Res Function(ActivityFeed) then,
  ) = _$ActivityFeedCopyWithImpl<$Res, ActivityFeed>;
  @useResult
  $Res call({
    List<HouseholdEvent> items,
    String? nextCursor,
    bool loadingMore,
    AppException? error,
  });
}

class _$ActivityFeedCopyWithImpl<$Res, $Val extends ActivityFeed>
    implements $ActivityFeedCopyWith<$Res> {
  _$ActivityFeedCopyWithImpl(this._value, this._then);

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
            items: null == items ? _value.items : items as List<HouseholdEvent>,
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

abstract class _$$ActivityFeedImplCopyWith<$Res>
    implements $ActivityFeedCopyWith<$Res> {
  factory _$$ActivityFeedImplCopyWith(
    _$ActivityFeedImpl value,
    $Res Function(_$ActivityFeedImpl) then,
  ) = __$$ActivityFeedImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<HouseholdEvent> items,
    String? nextCursor,
    bool loadingMore,
    AppException? error,
  });
}

class __$$ActivityFeedImplCopyWithImpl<$Res>
    extends _$ActivityFeedCopyWithImpl<$Res, _$ActivityFeedImpl>
    implements _$$ActivityFeedImplCopyWith<$Res> {
  __$$ActivityFeedImplCopyWithImpl(
    _$ActivityFeedImpl _value,
    $Res Function(_$ActivityFeedImpl) _then,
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
      _$ActivityFeedImpl(
        items: null == items ? _value._items : items as List<HouseholdEvent>,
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

class _$ActivityFeedImpl implements _ActivityFeed {
  const _$ActivityFeedImpl({
    final List<HouseholdEvent> items = const <HouseholdEvent>[],
    this.nextCursor,
    this.loadingMore = false,
    this.error,
  }) : _items = items;

  final List<HouseholdEvent> _items;
  @override
  @JsonKey()
  List<HouseholdEvent> get items {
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
    return 'ActivityFeed(items: $items, nextCursor: $nextCursor, loadingMore: $loadingMore, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ActivityFeedImpl &&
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
  _$$ActivityFeedImplCopyWith<_$ActivityFeedImpl> get copyWith =>
      __$$ActivityFeedImplCopyWithImpl<_$ActivityFeedImpl>(this, _$identity);
}

abstract class _ActivityFeed implements ActivityFeed {
  const factory _ActivityFeed({
    final List<HouseholdEvent> items,
    final String? nextCursor,
    final bool loadingMore,
    final AppException? error,
  }) = _$ActivityFeedImpl;

  @override
  List<HouseholdEvent> get items;
  @override
  String? get nextCursor;
  @override
  bool get loadingMore;
  @override
  AppException? get error;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ActivityFeedImplCopyWith<_$ActivityFeedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
