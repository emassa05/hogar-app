part of 'suggestion_controller.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$SuggestionBoard {
  List<Suggestion> get items => throw _privateConstructorUsedError;
  GenerationStatus get generationStatus => throw _privateConstructorUsedError;
  bool get isAdmin => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String? get busyId => throw _privateConstructorUsedError;
  AppException? get error => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionBoardCopyWith<SuggestionBoard> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionBoardCopyWith<$Res> {
  factory $SuggestionBoardCopyWith(
    SuggestionBoard value,
    $Res Function(SuggestionBoard) then,
  ) = _$SuggestionBoardCopyWithImpl<$Res, SuggestionBoard>;
  @useResult
  $Res call({
    List<Suggestion> items,
    GenerationStatus generationStatus,
    bool isAdmin,
    String userId,
    String? busyId,
    AppException? error,
  });
}

class _$SuggestionBoardCopyWithImpl<$Res, $Val extends SuggestionBoard>
    implements $SuggestionBoardCopyWith<$Res> {
  _$SuggestionBoardCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? generationStatus = null,
    Object? isAdmin = null,
    Object? userId = null,
    Object? busyId = freezed,
    Object? error = freezed,
  }) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<Suggestion>,
            generationStatus: null == generationStatus
                ? _value.generationStatus
                : generationStatus as GenerationStatus,
            isAdmin: null == isAdmin ? _value.isAdmin : isAdmin as bool,
            userId: null == userId ? _value.userId : userId as String,
            busyId: freezed == busyId ? _value.busyId : busyId as String?,
            error: freezed == error ? _value.error : error as AppException?,
          )
          as $Val,
    );
  }
}

abstract class _$$SuggestionBoardImplCopyWith<$Res>
    implements $SuggestionBoardCopyWith<$Res> {
  factory _$$SuggestionBoardImplCopyWith(
    _$SuggestionBoardImpl value,
    $Res Function(_$SuggestionBoardImpl) then,
  ) = __$$SuggestionBoardImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<Suggestion> items,
    GenerationStatus generationStatus,
    bool isAdmin,
    String userId,
    String? busyId,
    AppException? error,
  });
}

class __$$SuggestionBoardImplCopyWithImpl<$Res>
    extends _$SuggestionBoardCopyWithImpl<$Res, _$SuggestionBoardImpl>
    implements _$$SuggestionBoardImplCopyWith<$Res> {
  __$$SuggestionBoardImplCopyWithImpl(
    _$SuggestionBoardImpl _value,
    $Res Function(_$SuggestionBoardImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? generationStatus = null,
    Object? isAdmin = null,
    Object? userId = null,
    Object? busyId = freezed,
    Object? error = freezed,
  }) {
    return _then(
      _$SuggestionBoardImpl(
        items: null == items ? _value._items : items as List<Suggestion>,
        generationStatus: null == generationStatus
            ? _value.generationStatus
            : generationStatus as GenerationStatus,
        isAdmin: null == isAdmin ? _value.isAdmin : isAdmin as bool,
        userId: null == userId ? _value.userId : userId as String,
        busyId: freezed == busyId ? _value.busyId : busyId as String?,
        error: freezed == error ? _value.error : error as AppException?,
      ),
    );
  }
}

class _$SuggestionBoardImpl extends _SuggestionBoard {
  const _$SuggestionBoardImpl({
    final List<Suggestion> items = const [],
    this.generationStatus = GenerationStatus.active,
    this.isAdmin = false,
    this.userId = '',
    this.busyId,
    this.error,
  }) : _items = items,
       super._();

  final List<Suggestion> _items;
  @override
  @JsonKey()
  List<Suggestion> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  @JsonKey()
  final GenerationStatus generationStatus;
  @override
  @JsonKey()
  final bool isAdmin;
  @override
  @JsonKey()
  final String userId;
  @override
  final String? busyId;
  @override
  final AppException? error;

  @override
  String toString() {
    return 'SuggestionBoard(items: $items, generationStatus: $generationStatus, isAdmin: $isAdmin, userId: $userId, busyId: $busyId, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionBoardImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.generationStatus, generationStatus) ||
                other.generationStatus == generationStatus) &&
            (identical(other.isAdmin, isAdmin) || other.isAdmin == isAdmin) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.busyId, busyId) || other.busyId == busyId) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    generationStatus,
    isAdmin,
    userId,
    busyId,
    error,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionBoardImplCopyWith<_$SuggestionBoardImpl> get copyWith =>
      __$$SuggestionBoardImplCopyWithImpl<_$SuggestionBoardImpl>(
        this,
        _$identity,
      );
}

abstract class _SuggestionBoard extends SuggestionBoard {
  const factory _SuggestionBoard({
    final List<Suggestion> items,
    final GenerationStatus generationStatus,
    final bool isAdmin,
    final String userId,
    final String? busyId,
    final AppException? error,
  }) = _$SuggestionBoardImpl;
  const _SuggestionBoard._() : super._();

  @override
  List<Suggestion> get items;
  @override
  GenerationStatus get generationStatus;
  @override
  bool get isAdmin;
  @override
  String get userId;
  @override
  String? get busyId;
  @override
  AppException? get error;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionBoardImplCopyWith<_$SuggestionBoardImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
