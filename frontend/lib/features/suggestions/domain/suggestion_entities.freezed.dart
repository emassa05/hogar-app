part of 'suggestion_entities.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$SuggestionFactor {
  String get code => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  UserReference? get member => throw _privateConstructorUsedError;
  double? get value => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionFactorCopyWith<SuggestionFactor> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionFactorCopyWith<$Res> {
  factory $SuggestionFactorCopyWith(
    SuggestionFactor value,
    $Res Function(SuggestionFactor) then,
  ) = _$SuggestionFactorCopyWithImpl<$Res, SuggestionFactor>;
  @useResult
  $Res call({
    String code,
    String description,
    UserReference? member,
    double? value,
  });

  $UserReferenceCopyWith<$Res>? get member;
}

class _$SuggestionFactorCopyWithImpl<$Res, $Val extends SuggestionFactor>
    implements $SuggestionFactorCopyWith<$Res> {
  _$SuggestionFactorCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? description = null,
    Object? member = freezed,
    Object? value = freezed,
  }) {
    return _then(
      _value.copyWith(
            code: null == code ? _value.code : code as String,
            description: null == description
                ? _value.description
                : description as String,
            member: freezed == member
                ? _value.member
                : member as UserReference?,
            value: freezed == value ? _value.value : value as double?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res>? get member {
    if (_value.member == null) {
      return null;
    }

    return $UserReferenceCopyWith<$Res>(_value.member!, (value) {
      return _then(_value.copyWith(member: value) as $Val);
    });
  }
}

abstract class _$$SuggestionFactorImplCopyWith<$Res>
    implements $SuggestionFactorCopyWith<$Res> {
  factory _$$SuggestionFactorImplCopyWith(
    _$SuggestionFactorImpl value,
    $Res Function(_$SuggestionFactorImpl) then,
  ) = __$$SuggestionFactorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String code,
    String description,
    UserReference? member,
    double? value,
  });

  @override
  $UserReferenceCopyWith<$Res>? get member;
}

class __$$SuggestionFactorImplCopyWithImpl<$Res>
    extends _$SuggestionFactorCopyWithImpl<$Res, _$SuggestionFactorImpl>
    implements _$$SuggestionFactorImplCopyWith<$Res> {
  __$$SuggestionFactorImplCopyWithImpl(
    _$SuggestionFactorImpl _value,
    $Res Function(_$SuggestionFactorImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? description = null,
    Object? member = freezed,
    Object? value = freezed,
  }) {
    return _then(
      _$SuggestionFactorImpl(
        code: null == code ? _value.code : code as String,
        description: null == description
            ? _value.description
            : description as String,
        member: freezed == member ? _value.member : member as UserReference?,
        value: freezed == value ? _value.value : value as double?,
      ),
    );
  }
}

class _$SuggestionFactorImpl implements _SuggestionFactor {
  const _$SuggestionFactorImpl({
    required this.code,
    required this.description,
    required this.member,
    required this.value,
  });

  @override
  final String code;
  @override
  final String description;
  @override
  final UserReference? member;
  @override
  final double? value;

  @override
  String toString() {
    return 'SuggestionFactor(code: $code, description: $description, member: $member, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionFactorImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, code, description, member, value);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionFactorImplCopyWith<_$SuggestionFactorImpl> get copyWith =>
      __$$SuggestionFactorImplCopyWithImpl<_$SuggestionFactorImpl>(
        this,
        _$identity,
      );
}

abstract class _SuggestionFactor implements SuggestionFactor {
  const factory _SuggestionFactor({
    required final String code,
    required final String description,
    required final UserReference? member,
    required final double? value,
  }) = _$SuggestionFactorImpl;

  @override
  String get code;
  @override
  String get description;
  @override
  UserReference? get member;
  @override
  double? get value;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionFactorImplCopyWith<_$SuggestionFactorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$SuggestionChange {
  String get taskId => throw _privateConstructorUsedError;
  String get participationId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  UserReference get from => throw _privateConstructorUsedError;
  UserReference get to => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionChangeCopyWith<SuggestionChange> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionChangeCopyWith<$Res> {
  factory $SuggestionChangeCopyWith(
    SuggestionChange value,
    $Res Function(SuggestionChange) then,
  ) = _$SuggestionChangeCopyWithImpl<$Res, SuggestionChange>;
  @useResult
  $Res call({
    String taskId,
    String participationId,
    String title,
    DateTime dueDate,
    UserReference from,
    UserReference to,
  });

  $UserReferenceCopyWith<$Res> get from;
  $UserReferenceCopyWith<$Res> get to;
}

class _$SuggestionChangeCopyWithImpl<$Res, $Val extends SuggestionChange>
    implements $SuggestionChangeCopyWith<$Res> {
  _$SuggestionChangeCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? participationId = null,
    Object? title = null,
    Object? dueDate = null,
    Object? from = null,
    Object? to = null,
  }) {
    return _then(
      _value.copyWith(
            taskId: null == taskId ? _value.taskId : taskId as String,
            participationId: null == participationId
                ? _value.participationId
                : participationId as String,
            title: null == title ? _value.title : title as String,
            dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
            from: null == from ? _value.from : from as UserReference,
            to: null == to ? _value.to : to as UserReference,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res> get from {
    return $UserReferenceCopyWith<$Res>(_value.from, (value) {
      return _then(_value.copyWith(from: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res> get to {
    return $UserReferenceCopyWith<$Res>(_value.to, (value) {
      return _then(_value.copyWith(to: value) as $Val);
    });
  }
}

abstract class _$$SuggestionChangeImplCopyWith<$Res>
    implements $SuggestionChangeCopyWith<$Res> {
  factory _$$SuggestionChangeImplCopyWith(
    _$SuggestionChangeImpl value,
    $Res Function(_$SuggestionChangeImpl) then,
  ) = __$$SuggestionChangeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String taskId,
    String participationId,
    String title,
    DateTime dueDate,
    UserReference from,
    UserReference to,
  });

  @override
  $UserReferenceCopyWith<$Res> get from;
  @override
  $UserReferenceCopyWith<$Res> get to;
}

class __$$SuggestionChangeImplCopyWithImpl<$Res>
    extends _$SuggestionChangeCopyWithImpl<$Res, _$SuggestionChangeImpl>
    implements _$$SuggestionChangeImplCopyWith<$Res> {
  __$$SuggestionChangeImplCopyWithImpl(
    _$SuggestionChangeImpl _value,
    $Res Function(_$SuggestionChangeImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskId = null,
    Object? participationId = null,
    Object? title = null,
    Object? dueDate = null,
    Object? from = null,
    Object? to = null,
  }) {
    return _then(
      _$SuggestionChangeImpl(
        taskId: null == taskId ? _value.taskId : taskId as String,
        participationId: null == participationId
            ? _value.participationId
            : participationId as String,
        title: null == title ? _value.title : title as String,
        dueDate: null == dueDate ? _value.dueDate : dueDate as DateTime,
        from: null == from ? _value.from : from as UserReference,
        to: null == to ? _value.to : to as UserReference,
      ),
    );
  }
}

class _$SuggestionChangeImpl implements _SuggestionChange {
  const _$SuggestionChangeImpl({
    required this.taskId,
    required this.participationId,
    required this.title,
    required this.dueDate,
    required this.from,
    required this.to,
  });

  @override
  final String taskId;
  @override
  final String participationId;
  @override
  final String title;
  @override
  final DateTime dueDate;
  @override
  final UserReference from;
  @override
  final UserReference to;

  @override
  String toString() {
    return 'SuggestionChange(taskId: $taskId, participationId: $participationId, title: $title, dueDate: $dueDate, from: $from, to: $to)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionChangeImpl &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.participationId, participationId) ||
                other.participationId == participationId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.from, from) || other.from == from) &&
            (identical(other.to, to) || other.to == to));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    taskId,
    participationId,
    title,
    dueDate,
    from,
    to,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionChangeImplCopyWith<_$SuggestionChangeImpl> get copyWith =>
      __$$SuggestionChangeImplCopyWithImpl<_$SuggestionChangeImpl>(
        this,
        _$identity,
      );
}

abstract class _SuggestionChange implements SuggestionChange {
  const factory _SuggestionChange({
    required final String taskId,
    required final String participationId,
    required final String title,
    required final DateTime dueDate,
    required final UserReference from,
    required final UserReference to,
  }) = _$SuggestionChangeImpl;

  @override
  String get taskId;
  @override
  String get participationId;
  @override
  String get title;
  @override
  DateTime get dueDate;
  @override
  UserReference get from;
  @override
  UserReference get to;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionChangeImplCopyWith<_$SuggestionChangeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$SuggestionAgreement {
  UserReference get member => throw _privateConstructorUsedError;
  AgreementDecision get decision => throw _privateConstructorUsedError;
  DateTime? get decidedAt => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionAgreementCopyWith<SuggestionAgreement> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionAgreementCopyWith<$Res> {
  factory $SuggestionAgreementCopyWith(
    SuggestionAgreement value,
    $Res Function(SuggestionAgreement) then,
  ) = _$SuggestionAgreementCopyWithImpl<$Res, SuggestionAgreement>;
  @useResult
  $Res call({
    UserReference member,
    AgreementDecision decision,
    DateTime? decidedAt,
  });

  $UserReferenceCopyWith<$Res> get member;
}

class _$SuggestionAgreementCopyWithImpl<$Res, $Val extends SuggestionAgreement>
    implements $SuggestionAgreementCopyWith<$Res> {
  _$SuggestionAgreementCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? decision = null,
    Object? decidedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReference,
            decision: null == decision
                ? _value.decision
                : decision as AgreementDecision,
            decidedAt: freezed == decidedAt
                ? _value.decidedAt
                : decidedAt as DateTime?,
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

abstract class _$$SuggestionAgreementImplCopyWith<$Res>
    implements $SuggestionAgreementCopyWith<$Res> {
  factory _$$SuggestionAgreementImplCopyWith(
    _$SuggestionAgreementImpl value,
    $Res Function(_$SuggestionAgreementImpl) then,
  ) = __$$SuggestionAgreementImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReference member,
    AgreementDecision decision,
    DateTime? decidedAt,
  });

  @override
  $UserReferenceCopyWith<$Res> get member;
}

class __$$SuggestionAgreementImplCopyWithImpl<$Res>
    extends _$SuggestionAgreementCopyWithImpl<$Res, _$SuggestionAgreementImpl>
    implements _$$SuggestionAgreementImplCopyWith<$Res> {
  __$$SuggestionAgreementImplCopyWithImpl(
    _$SuggestionAgreementImpl _value,
    $Res Function(_$SuggestionAgreementImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? decision = null,
    Object? decidedAt = freezed,
  }) {
    return _then(
      _$SuggestionAgreementImpl(
        member: null == member ? _value.member : member as UserReference,
        decision: null == decision
            ? _value.decision
            : decision as AgreementDecision,
        decidedAt: freezed == decidedAt
            ? _value.decidedAt
            : decidedAt as DateTime?,
      ),
    );
  }
}

class _$SuggestionAgreementImpl implements _SuggestionAgreement {
  const _$SuggestionAgreementImpl({
    required this.member,
    required this.decision,
    required this.decidedAt,
  });

  @override
  final UserReference member;
  @override
  final AgreementDecision decision;
  @override
  final DateTime? decidedAt;

  @override
  String toString() {
    return 'SuggestionAgreement(member: $member, decision: $decision, decidedAt: $decidedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionAgreementImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.decision, decision) ||
                other.decision == decision) &&
            (identical(other.decidedAt, decidedAt) ||
                other.decidedAt == decidedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, member, decision, decidedAt);

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionAgreementImplCopyWith<_$SuggestionAgreementImpl> get copyWith =>
      __$$SuggestionAgreementImplCopyWithImpl<_$SuggestionAgreementImpl>(
        this,
        _$identity,
      );
}

abstract class _SuggestionAgreement implements SuggestionAgreement {
  const factory _SuggestionAgreement({
    required final UserReference member,
    required final AgreementDecision decision,
    required final DateTime? decidedAt,
  }) = _$SuggestionAgreementImpl;

  @override
  UserReference get member;
  @override
  AgreementDecision get decision;
  @override
  DateTime? get decidedAt;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionAgreementImplCopyWith<_$SuggestionAgreementImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$Suggestion {
  String get id => throw _privateConstructorUsedError;
  SuggestionStatus get status => throw _privateConstructorUsedError;
  String get summary => throw _privateConstructorUsedError;
  List<SuggestionFactor> get factors => throw _privateConstructorUsedError;
  List<SuggestionChange> get changes => throw _privateConstructorUsedError;
  List<SuggestionAgreement> get agreements =>
      throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get resolvedAt => throw _privateConstructorUsedError;
  UserReference? get resolvedBy => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionCopyWith<Suggestion> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionCopyWith<$Res> {
  factory $SuggestionCopyWith(
    Suggestion value,
    $Res Function(Suggestion) then,
  ) = _$SuggestionCopyWithImpl<$Res, Suggestion>;
  @useResult
  $Res call({
    String id,
    SuggestionStatus status,
    String summary,
    List<SuggestionFactor> factors,
    List<SuggestionChange> changes,
    List<SuggestionAgreement> agreements,
    DateTime createdAt,
    DateTime? resolvedAt,
    UserReference? resolvedBy,
  });

  $UserReferenceCopyWith<$Res>? get resolvedBy;
}

class _$SuggestionCopyWithImpl<$Res, $Val extends Suggestion>
    implements $SuggestionCopyWith<$Res> {
  _$SuggestionCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? status = null,
    Object? summary = null,
    Object? factors = null,
    Object? changes = null,
    Object? agreements = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
    Object? resolvedBy = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id ? _value.id : id as String,
            status: null == status ? _value.status : status as SuggestionStatus,
            summary: null == summary ? _value.summary : summary as String,
            factors: null == factors
                ? _value.factors
                : factors as List<SuggestionFactor>,
            changes: null == changes
                ? _value.changes
                : changes as List<SuggestionChange>,
            agreements: null == agreements
                ? _value.agreements
                : agreements as List<SuggestionAgreement>,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt as DateTime,
            resolvedAt: freezed == resolvedAt
                ? _value.resolvedAt
                : resolvedAt as DateTime?,
            resolvedBy: freezed == resolvedBy
                ? _value.resolvedBy
                : resolvedBy as UserReference?,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $UserReferenceCopyWith<$Res>? get resolvedBy {
    if (_value.resolvedBy == null) {
      return null;
    }

    return $UserReferenceCopyWith<$Res>(_value.resolvedBy!, (value) {
      return _then(_value.copyWith(resolvedBy: value) as $Val);
    });
  }
}

abstract class _$$SuggestionImplCopyWith<$Res>
    implements $SuggestionCopyWith<$Res> {
  factory _$$SuggestionImplCopyWith(
    _$SuggestionImpl value,
    $Res Function(_$SuggestionImpl) then,
  ) = __$$SuggestionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    SuggestionStatus status,
    String summary,
    List<SuggestionFactor> factors,
    List<SuggestionChange> changes,
    List<SuggestionAgreement> agreements,
    DateTime createdAt,
    DateTime? resolvedAt,
    UserReference? resolvedBy,
  });

  @override
  $UserReferenceCopyWith<$Res>? get resolvedBy;
}

class __$$SuggestionImplCopyWithImpl<$Res>
    extends _$SuggestionCopyWithImpl<$Res, _$SuggestionImpl>
    implements _$$SuggestionImplCopyWith<$Res> {
  __$$SuggestionImplCopyWithImpl(
    _$SuggestionImpl _value,
    $Res Function(_$SuggestionImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? status = null,
    Object? summary = null,
    Object? factors = null,
    Object? changes = null,
    Object? agreements = null,
    Object? createdAt = null,
    Object? resolvedAt = freezed,
    Object? resolvedBy = freezed,
  }) {
    return _then(
      _$SuggestionImpl(
        id: null == id ? _value.id : id as String,
        status: null == status ? _value.status : status as SuggestionStatus,
        summary: null == summary ? _value.summary : summary as String,
        factors: null == factors
            ? _value._factors
            : factors as List<SuggestionFactor>,
        changes: null == changes
            ? _value._changes
            : changes as List<SuggestionChange>,
        agreements: null == agreements
            ? _value._agreements
            : agreements as List<SuggestionAgreement>,
        createdAt: null == createdAt ? _value.createdAt : createdAt as DateTime,
        resolvedAt: freezed == resolvedAt
            ? _value.resolvedAt
            : resolvedAt as DateTime?,
        resolvedBy: freezed == resolvedBy
            ? _value.resolvedBy
            : resolvedBy as UserReference?,
      ),
    );
  }
}

class _$SuggestionImpl extends _Suggestion {
  const _$SuggestionImpl({
    required this.id,
    required this.status,
    required this.summary,
    required final List<SuggestionFactor> factors,
    required final List<SuggestionChange> changes,
    required final List<SuggestionAgreement> agreements,
    required this.createdAt,
    required this.resolvedAt,
    required this.resolvedBy,
  }) : _factors = factors,
       _changes = changes,
       _agreements = agreements,
       super._();

  @override
  final String id;
  @override
  final SuggestionStatus status;
  @override
  final String summary;
  final List<SuggestionFactor> _factors;
  @override
  List<SuggestionFactor> get factors {
    if (_factors is EqualUnmodifiableListView) return _factors;
    return EqualUnmodifiableListView(_factors);
  }

  final List<SuggestionChange> _changes;
  @override
  List<SuggestionChange> get changes {
    if (_changes is EqualUnmodifiableListView) return _changes;
    return EqualUnmodifiableListView(_changes);
  }

  final List<SuggestionAgreement> _agreements;
  @override
  List<SuggestionAgreement> get agreements {
    if (_agreements is EqualUnmodifiableListView) return _agreements;
    return EqualUnmodifiableListView(_agreements);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime? resolvedAt;
  @override
  final UserReference? resolvedBy;

  @override
  String toString() {
    return 'Suggestion(id: $id, status: $status, summary: $summary, factors: $factors, changes: $changes, agreements: $agreements, createdAt: $createdAt, resolvedAt: $resolvedAt, resolvedBy: $resolvedBy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._factors, _factors) &&
            const DeepCollectionEquality().equals(other._changes, _changes) &&
            const DeepCollectionEquality().equals(
              other._agreements,
              _agreements,
            ) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.resolvedAt, resolvedAt) ||
                other.resolvedAt == resolvedAt) &&
            (identical(other.resolvedBy, resolvedBy) ||
                other.resolvedBy == resolvedBy));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    status,
    summary,
    const DeepCollectionEquality().hash(_factors),
    const DeepCollectionEquality().hash(_changes),
    const DeepCollectionEquality().hash(_agreements),
    createdAt,
    resolvedAt,
    resolvedBy,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionImplCopyWith<_$SuggestionImpl> get copyWith =>
      __$$SuggestionImplCopyWithImpl<_$SuggestionImpl>(this, _$identity);
}

abstract class _Suggestion extends Suggestion {
  const factory _Suggestion({
    required final String id,
    required final SuggestionStatus status,
    required final String summary,
    required final List<SuggestionFactor> factors,
    required final List<SuggestionChange> changes,
    required final List<SuggestionAgreement> agreements,
    required final DateTime createdAt,
    required final DateTime? resolvedAt,
    required final UserReference? resolvedBy,
  }) = _$SuggestionImpl;
  const _Suggestion._() : super._();

  @override
  String get id;
  @override
  SuggestionStatus get status;
  @override
  String get summary;
  @override
  List<SuggestionFactor> get factors;
  @override
  List<SuggestionChange> get changes;
  @override
  List<SuggestionAgreement> get agreements;
  @override
  DateTime get createdAt;
  @override
  DateTime? get resolvedAt;
  @override
  UserReference? get resolvedBy;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionImplCopyWith<_$SuggestionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$SuggestionPage {
  List<Suggestion> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  GenerationStatus get generationStatus => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuggestionPageCopyWith<SuggestionPage> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $SuggestionPageCopyWith<$Res> {
  factory $SuggestionPageCopyWith(
    SuggestionPage value,
    $Res Function(SuggestionPage) then,
  ) = _$SuggestionPageCopyWithImpl<$Res, SuggestionPage>;
  @useResult
  $Res call({
    List<Suggestion> items,
    String? nextCursor,
    GenerationStatus generationStatus,
  });
}

class _$SuggestionPageCopyWithImpl<$Res, $Val extends SuggestionPage>
    implements $SuggestionPageCopyWith<$Res> {
  _$SuggestionPageCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? generationStatus = null,
  }) {
    return _then(
      _value.copyWith(
            items: null == items ? _value.items : items as List<Suggestion>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor as String?,
            generationStatus: null == generationStatus
                ? _value.generationStatus
                : generationStatus as GenerationStatus,
          )
          as $Val,
    );
  }
}

abstract class _$$SuggestionPageImplCopyWith<$Res>
    implements $SuggestionPageCopyWith<$Res> {
  factory _$$SuggestionPageImplCopyWith(
    _$SuggestionPageImpl value,
    $Res Function(_$SuggestionPageImpl) then,
  ) = __$$SuggestionPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<Suggestion> items,
    String? nextCursor,
    GenerationStatus generationStatus,
  });
}

class __$$SuggestionPageImplCopyWithImpl<$Res>
    extends _$SuggestionPageCopyWithImpl<$Res, _$SuggestionPageImpl>
    implements _$$SuggestionPageImplCopyWith<$Res> {
  __$$SuggestionPageImplCopyWithImpl(
    _$SuggestionPageImpl _value,
    $Res Function(_$SuggestionPageImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? generationStatus = null,
  }) {
    return _then(
      _$SuggestionPageImpl(
        items: null == items ? _value._items : items as List<Suggestion>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor as String?,
        generationStatus: null == generationStatus
            ? _value.generationStatus
            : generationStatus as GenerationStatus,
      ),
    );
  }
}

class _$SuggestionPageImpl implements _SuggestionPage {
  const _$SuggestionPageImpl({
    required final List<Suggestion> items,
    required this.nextCursor,
    required this.generationStatus,
  }) : _items = items;

  final List<Suggestion> _items;
  @override
  List<Suggestion> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  final GenerationStatus generationStatus;

  @override
  String toString() {
    return 'SuggestionPage(items: $items, nextCursor: $nextCursor, generationStatus: $generationStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuggestionPageImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.generationStatus, generationStatus) ||
                other.generationStatus == generationStatus));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    generationStatus,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuggestionPageImplCopyWith<_$SuggestionPageImpl> get copyWith =>
      __$$SuggestionPageImplCopyWithImpl<_$SuggestionPageImpl>(
        this,
        _$identity,
      );
}

abstract class _SuggestionPage implements SuggestionPage {
  const factory _SuggestionPage({
    required final List<Suggestion> items,
    required final String? nextCursor,
    required final GenerationStatus generationStatus,
  }) = _$SuggestionPageImpl;

  @override
  List<Suggestion> get items;
  @override
  String? get nextCursor;
  @override
  GenerationStatus get generationStatus;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuggestionPageImplCopyWith<_$SuggestionPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
