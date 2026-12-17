part of 'household_event.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$HouseholdEvent {
  String get id => throw _privateConstructorUsedError;
  HouseholdEventType get type => throw _privateConstructorUsedError;
  UserReference? get actor => throw _privateConstructorUsedError;
  DateTime get occurredAt => throw _privateConstructorUsedError;
  String get taskTitle => throw _privateConstructorUsedError;
  bool get taskDeleted => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdEventCopyWith<HouseholdEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HouseholdEventCopyWith<$Res> {
  factory $HouseholdEventCopyWith(
    HouseholdEvent value,
    $Res Function(HouseholdEvent) then,
  ) = _$HouseholdEventCopyWithImpl<$Res, HouseholdEvent>;
  @useResult
  $Res call({
    String id,
    HouseholdEventType type,
    UserReference? actor,
    DateTime occurredAt,
    String taskTitle,
    bool taskDeleted,
  });

  $UserReferenceCopyWith<$Res>? get actor;
}

class _$HouseholdEventCopyWithImpl<$Res, $Val extends HouseholdEvent>
    implements $HouseholdEventCopyWith<$Res> {
  _$HouseholdEventCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? taskTitle = null,
    Object? taskDeleted = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            type: null == type ? _value.type : type as HouseholdEventType,
            actor: freezed == actor ? _value.actor : actor as UserReference?,
            occurredAt: null == occurredAt
                ? _value.occurredAt
                : occurredAt as DateTime,
            taskTitle: null == taskTitle
                ? _value.taskTitle
                : taskTitle as String,
            taskDeleted: null == taskDeleted
                ? _value.taskDeleted
                : taskDeleted as bool,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res>? get actor {
    if (_value.actor == null) {
      return null;
    }

    return $UserReferenceCopyWith<$Res>(_value.actor!, (value) {
      return _then(_value.copyWith(actor: value) as $Val);
    });
  }
}

abstract class _$$HouseholdEventImplCopyWith<$Res>
    implements $HouseholdEventCopyWith<$Res> {
  factory _$$HouseholdEventImplCopyWith(
    _$HouseholdEventImpl value,
    $Res Function(_$HouseholdEventImpl) then,
  ) = __$$HouseholdEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    HouseholdEventType type,
    UserReference? actor,
    DateTime occurredAt,
    String taskTitle,
    bool taskDeleted,
  });

  @override
  $UserReferenceCopyWith<$Res>? get actor;
}

class __$$HouseholdEventImplCopyWithImpl<$Res>
    extends _$HouseholdEventCopyWithImpl<$Res, _$HouseholdEventImpl>
    implements _$$HouseholdEventImplCopyWith<$Res> {
  __$$HouseholdEventImplCopyWithImpl(
    _$HouseholdEventImpl _value,
    $Res Function(_$HouseholdEventImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? actor = freezed,
    Object? occurredAt = null,
    Object? taskTitle = null,
    Object? taskDeleted = null,
  }) {
    return _then(
      _$HouseholdEventImpl(
        id: null == id ? _value.id : id as String,
        type: null == type ? _value.type : type as HouseholdEventType,
        actor: freezed == actor ? _value.actor : actor as UserReference?,
        occurredAt: null == occurredAt
            ? _value.occurredAt
            : occurredAt as DateTime,
        taskTitle: null == taskTitle ? _value.taskTitle : taskTitle as String,
        taskDeleted: null == taskDeleted
            ? _value.taskDeleted
            : taskDeleted as bool,
      ),
    );
  }
}

class _$HouseholdEventImpl implements _HouseholdEvent {
  const _$HouseholdEventImpl({
    required this.id,
    required this.type,
    required this.actor,
    required this.occurredAt,
    required this.taskTitle,
    required this.taskDeleted,
  });

  @override
  final String id;
  @override
  final HouseholdEventType type;
  @override
  final UserReference? actor;
  @override
  final DateTime occurredAt;
  @override
  final String taskTitle;
  @override
  final bool taskDeleted;

  @override
  String toString() {
    return 'HouseholdEvent(id: $id, type: $type, actor: $actor, occurredAt: $occurredAt, taskTitle: $taskTitle, taskDeleted: $taskDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdEventImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.actor, actor) || other.actor == actor) &&
            (identical(other.occurredAt, occurredAt) ||
                other.occurredAt == occurredAt) &&
            (identical(other.taskTitle, taskTitle) ||
                other.taskTitle == taskTitle) &&
            (identical(other.taskDeleted, taskDeleted) ||
                other.taskDeleted == taskDeleted));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    actor,
    occurredAt,
    taskTitle,
    taskDeleted,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseholdEventImplCopyWith<_$HouseholdEventImpl> get copyWith =>
      __$$HouseholdEventImplCopyWithImpl<_$HouseholdEventImpl>(
        this,
        _$identity,
      );
}

abstract class _HouseholdEvent implements HouseholdEvent {
  const factory _HouseholdEvent({
    required final String id,
    required final HouseholdEventType type,
    required final UserReference? actor,
    required final DateTime occurredAt,
    required final String taskTitle,
    required final bool taskDeleted,
  }) = _$HouseholdEventImpl;

  @override
  String get id;
  @override
  HouseholdEventType get type;
  @override
  UserReference? get actor;
  @override
  DateTime get occurredAt;
  @override
  String get taskTitle;
  @override
  bool get taskDeleted;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdEventImplCopyWith<_$HouseholdEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$HouseholdEventPage {
  List<HouseholdEvent> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseholdEventPageCopyWith<HouseholdEventPage> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $HouseholdEventPageCopyWith<$Res> {
  factory $HouseholdEventPageCopyWith(
    HouseholdEventPage value,
    $Res Function(HouseholdEventPage) then,
  ) = _$HouseholdEventPageCopyWithImpl<$Res, HouseholdEventPage>;
  @useResult
  $Res call({List<HouseholdEvent> items, String? nextCursor});
}

class _$HouseholdEventPageCopyWithImpl<$Res, $Val extends HouseholdEventPage>
    implements $HouseholdEventPageCopyWith<$Res> {
  _$HouseholdEventPageCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<HouseholdEvent>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
          )
          as $Val,
    );
  }
}

abstract class _$$HouseholdEventPageImplCopyWith<$Res>
    implements $HouseholdEventPageCopyWith<$Res> {
  factory _$$HouseholdEventPageImplCopyWith(
    _$HouseholdEventPageImpl value,
    $Res Function(_$HouseholdEventPageImpl) then,
  ) = __$$HouseholdEventPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<HouseholdEvent> items, String? nextCursor});
}

class __$$HouseholdEventPageImplCopyWithImpl<$Res>
    extends _$HouseholdEventPageCopyWithImpl<$Res, _$HouseholdEventPageImpl>
    implements _$$HouseholdEventPageImplCopyWith<$Res> {
  __$$HouseholdEventPageImplCopyWithImpl(
    _$HouseholdEventPageImpl _value,
    $Res Function(_$HouseholdEventPageImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? items = null, Object? nextCursor = freezed}) {
    return _then(
      _$HouseholdEventPageImpl(
        items: null == items ? _value._items : items as List<HouseholdEvent>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
      ),
    );
  }
}

class _$HouseholdEventPageImpl implements _HouseholdEventPage {
  const _$HouseholdEventPageImpl({
    required final List<HouseholdEvent> items,
    required this.nextCursor,
  }) : _items = items;

  final List<HouseholdEvent> _items;
  @override
  List<HouseholdEvent> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;

  @override
  String toString() {
    return 'HouseholdEventPage(items: $items, nextCursor: $nextCursor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseholdEventPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseholdEventPageImplCopyWith<_$HouseholdEventPageImpl> get copyWith =>
      __$$HouseholdEventPageImplCopyWithImpl<_$HouseholdEventPageImpl>(
        this,
        _$identity,
      );
}

abstract class _HouseholdEventPage implements HouseholdEventPage {
  const factory _HouseholdEventPage({
    required final List<HouseholdEvent> items,
    required final String? nextCursor,
  }) = _$HouseholdEventPageImpl;

  @override
  List<HouseholdEvent> get items;
  @override
  String? get nextCursor;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseholdEventPageImplCopyWith<_$HouseholdEventPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
