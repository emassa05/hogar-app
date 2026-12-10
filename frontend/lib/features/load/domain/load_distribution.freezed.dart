part of 'load_distribution.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$MemberLoad {
  UserReference get member => throw _privateConstructorUsedError;
  int? get capacityPercent => throw _privateConstructorUsedError;
  LoadFigures get planned => throw _privateConstructorUsedError;
  LoadFigures get completed => throw _privateConstructorUsedError;
  LoadFigures get previousPlanned => throw _privateConstructorUsedError;
  LoadFigures get previousCompleted => throw _privateConstructorUsedError;
  double? get plannedSharePercent => throw _privateConstructorUsedError;
  double? get completedSharePercent => throw _privateConstructorUsedError;
  double? get deviationPoints => throw _privateConstructorUsedError;
  bool? get isImbalanced => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberLoadCopyWith<MemberLoad> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberLoadCopyWith<$Res> {
  factory $MemberLoadCopyWith(
    MemberLoad value,
    $Res Function(MemberLoad) then,
  ) = _$MemberLoadCopyWithImpl<$Res, MemberLoad>;
  @useResult
  $Res call({
    UserReference member,
    int? capacityPercent,
    LoadFigures planned,
    LoadFigures completed,
    LoadFigures previousPlanned,
    LoadFigures previousCompleted,
    double? plannedSharePercent,
    double? completedSharePercent,
    double? deviationPoints,
    bool? isImbalanced,
  });

  $UserReferenceCopyWith<$Res> get member;
  $LoadFiguresCopyWith<$Res> get planned;
  $LoadFiguresCopyWith<$Res> get completed;
  $LoadFiguresCopyWith<$Res> get previousPlanned;
  $LoadFiguresCopyWith<$Res> get previousCompleted;
}

class _$MemberLoadCopyWithImpl<$Res, $Val extends MemberLoad>
    implements $MemberLoadCopyWith<$Res> {
  _$MemberLoadCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? previousPlanned = null,
    Object? previousCompleted = null,
    Object? plannedSharePercent = freezed,
    Object? completedSharePercent = freezed,
    Object? deviationPoints = freezed,
    Object? isImbalanced = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReference,
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
            planned: null == planned ? _value.planned : planned as LoadFigures,
            completed: null == completed
                ? _value.completed
                : completed as LoadFigures,
            previousPlanned: null == previousPlanned
                ? _value.previousPlanned
                : previousPlanned as LoadFigures,
            previousCompleted: null == previousCompleted
                ? _value.previousCompleted
                : previousCompleted as LoadFigures,
            plannedSharePercent: freezed == plannedSharePercent
                ? _value.plannedSharePercent
                : plannedSharePercent as double?,
            completedSharePercent: freezed == completedSharePercent
                ? _value.completedSharePercent
                : completedSharePercent as double?,
            deviationPoints: freezed == deviationPoints
                ? _value.deviationPoints
                : deviationPoints as double?,
            isImbalanced: freezed == isImbalanced
                ? _value.isImbalanced
                : isImbalanced as bool?,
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

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get planned {
    return $LoadFiguresCopyWith<$Res>(_value.planned, (value) {
      return _then(_value.copyWith(planned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get completed {
    return $LoadFiguresCopyWith<$Res>(_value.completed, (value) {
      return _then(_value.copyWith(completed: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get previousPlanned {
    return $LoadFiguresCopyWith<$Res>(_value.previousPlanned, (value) {
      return _then(_value.copyWith(previousPlanned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get previousCompleted {
    return $LoadFiguresCopyWith<$Res>(_value.previousCompleted, (value) {
      return _then(_value.copyWith(previousCompleted: value) as $Val);
    });
  }
}

abstract class _$$MemberLoadImplCopyWith<$Res>
    implements $MemberLoadCopyWith<$Res> {
  factory _$$MemberLoadImplCopyWith(
    _$MemberLoadImpl value,
    $Res Function(_$MemberLoadImpl) then,
  ) = __$$MemberLoadImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReference member,
    int? capacityPercent,
    LoadFigures planned,
    LoadFigures completed,
    LoadFigures previousPlanned,
    LoadFigures previousCompleted,
    double? plannedSharePercent,
    double? completedSharePercent,
    double? deviationPoints,
    bool? isImbalanced,
  });

  @override
  $UserReferenceCopyWith<$Res> get member;
  @override
  $LoadFiguresCopyWith<$Res> get planned;
  @override
  $LoadFiguresCopyWith<$Res> get completed;
  @override
  $LoadFiguresCopyWith<$Res> get previousPlanned;
  @override
  $LoadFiguresCopyWith<$Res> get previousCompleted;
}

class __$$MemberLoadImplCopyWithImpl<$Res>
    extends _$MemberLoadCopyWithImpl<$Res, _$MemberLoadImpl>
    implements _$$MemberLoadImplCopyWith<$Res> {
  __$$MemberLoadImplCopyWithImpl(
    _$MemberLoadImpl _value,
    $Res Function(_$MemberLoadImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? capacityPercent = freezed,
    Object? planned = null,
    Object? completed = null,
    Object? previousPlanned = null,
    Object? previousCompleted = null,
    Object? plannedSharePercent = freezed,
    Object? completedSharePercent = freezed,
    Object? deviationPoints = freezed,
    Object? isImbalanced = freezed,
  }) {
    return _then(
      _$MemberLoadImpl(
        member: null == member ? _value.member : member as UserReference,
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
        planned: null == planned ? _value.planned : planned as LoadFigures,
        completed: null == completed
            ? _value.completed
            : completed as LoadFigures,
        previousPlanned: null == previousPlanned
            ? _value.previousPlanned
            : previousPlanned as LoadFigures,
        previousCompleted: null == previousCompleted
            ? _value.previousCompleted
            : previousCompleted as LoadFigures,
        plannedSharePercent: freezed == plannedSharePercent
            ? _value.plannedSharePercent
            : plannedSharePercent as double?,
        completedSharePercent: freezed == completedSharePercent
            ? _value.completedSharePercent
            : completedSharePercent as double?,
        deviationPoints: freezed == deviationPoints
            ? _value.deviationPoints
            : deviationPoints as double?,
        isImbalanced: freezed == isImbalanced
            ? _value.isImbalanced
            : isImbalanced as bool?,
      ),
    );
  }
}

class _$MemberLoadImpl implements _MemberLoad {
  const _$MemberLoadImpl({
    required this.member,
    required this.capacityPercent,
    required this.planned,
    required this.completed,
    required this.previousPlanned,
    required this.previousCompleted,
    required this.plannedSharePercent,
    required this.completedSharePercent,
    required this.deviationPoints,
    required this.isImbalanced,
  });

  @override
  final UserReference member;
  @override
  final int? capacityPercent;
  @override
  final LoadFigures planned;
  @override
  final LoadFigures completed;
  @override
  final LoadFigures previousPlanned;
  @override
  final LoadFigures previousCompleted;
  @override
  final double? plannedSharePercent;
  @override
  final double? completedSharePercent;
  @override
  final double? deviationPoints;
  @override
  final bool? isImbalanced;

  @override
  String toString() {
    return 'MemberLoad(member: $member, capacityPercent: $capacityPercent, planned: $planned, completed: $completed, previousPlanned: $previousPlanned, previousCompleted: $previousCompleted, plannedSharePercent: $plannedSharePercent, completedSharePercent: $completedSharePercent, deviationPoints: $deviationPoints, isImbalanced: $isImbalanced)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberLoadImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            (identical(other.previousPlanned, previousPlanned) ||
                other.previousPlanned == previousPlanned) &&
            (identical(other.previousCompleted, previousCompleted) ||
                other.previousCompleted == previousCompleted) &&
            (identical(other.plannedSharePercent, plannedSharePercent) ||
                other.plannedSharePercent == plannedSharePercent) &&
            (identical(other.completedSharePercent, completedSharePercent) ||
                other.completedSharePercent == completedSharePercent) &&
            (identical(other.deviationPoints, deviationPoints) ||
                other.deviationPoints == deviationPoints) &&
            (identical(other.isImbalanced, isImbalanced) ||
                other.isImbalanced == isImbalanced));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    capacityPercent,
    planned,
    completed,
    previousPlanned,
    previousCompleted,
    plannedSharePercent,
    completedSharePercent,
    deviationPoints,
    isImbalanced,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberLoadImplCopyWith<_$MemberLoadImpl> get copyWith =>
      __$$MemberLoadImplCopyWithImpl<_$MemberLoadImpl>(this, _$identity);
}

abstract class _MemberLoad implements MemberLoad {
  const factory _MemberLoad({
    required final UserReference member,
    required final int? capacityPercent,
    required final LoadFigures planned,
    required final LoadFigures completed,
    required final LoadFigures previousPlanned,
    required final LoadFigures previousCompleted,
    required final double? plannedSharePercent,
    required final double? completedSharePercent,
    required final double? deviationPoints,
    required final bool? isImbalanced,
  }) = _$MemberLoadImpl;

  @override
  UserReference get member;
  @override
  int? get capacityPercent;
  @override
  LoadFigures get planned;
  @override
  LoadFigures get completed;
  @override
  LoadFigures get previousPlanned;
  @override
  LoadFigures get previousCompleted;
  @override
  double? get plannedSharePercent;
  @override
  double? get completedSharePercent;
  @override
  double? get deviationPoints;
  @override
  bool? get isImbalanced;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberLoadImplCopyWith<_$MemberLoadImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$LoadDistribution {
  LoadPeriod get period => throw _privateConstructorUsedError;
  DateTime get start => throw _privateConstructorUsedError;
  DateTime get end => throw _privateConstructorUsedError;
  CapacityStatus get capacityStatus => throw _privateConstructorUsedError;
  int? get imbalanceThresholdPercent => throw _privateConstructorUsedError;
  List<MemberLoad> get members => throw _privateConstructorUsedError;
  LoadFigures get totalPlanned => throw _privateConstructorUsedError;
  LoadFigures get totalCompleted => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadDistributionCopyWith<LoadDistribution> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadDistributionCopyWith<$Res> {
  factory $LoadDistributionCopyWith(
    LoadDistribution value,
    $Res Function(LoadDistribution) then,
  ) = _$LoadDistributionCopyWithImpl<$Res, LoadDistribution>;
  @useResult
  $Res call({
    LoadPeriod period,
    DateTime start,
    DateTime end,
    CapacityStatus capacityStatus,
    int? imbalanceThresholdPercent,
    List<MemberLoad> members,
    LoadFigures totalPlanned,
    LoadFigures totalCompleted,
  });

  $LoadFiguresCopyWith<$Res> get totalPlanned;
  $LoadFiguresCopyWith<$Res> get totalCompleted;
}

class _$LoadDistributionCopyWithImpl<$Res, $Val extends LoadDistribution>
    implements $LoadDistributionCopyWith<$Res> {
  _$LoadDistributionCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? start = null,
    Object? end = null,
    Object? capacityStatus = null,
    Object? imbalanceThresholdPercent = freezed,
    Object? members = null,
    Object? totalPlanned = null,
    Object? totalCompleted = null,
  }) {
    return _then(
      _value.copyWith(
            period: null == period ? _value.period : period as LoadPeriod,
            start: null == start ? _value.start : start as DateTime,
            end: null == end ? _value.end : end as DateTime,
            capacityStatus: null == capacityStatus
                ? _value.capacityStatus
                : capacityStatus as CapacityStatus,
            imbalanceThresholdPercent: freezed == imbalanceThresholdPercent
                ? _value.imbalanceThresholdPercent
                : imbalanceThresholdPercent as int?,
            members: null == members
                ? _value.members
                : members as List<MemberLoad>,
            totalPlanned: null == totalPlanned
                ? _value.totalPlanned
                : totalPlanned as LoadFigures,
            totalCompleted: null == totalCompleted
                ? _value.totalCompleted
                : totalCompleted as LoadFigures,
          )
          as $Val,
    );
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get totalPlanned {
    return $LoadFiguresCopyWith<$Res>(_value.totalPlanned, (value) {
      return _then(_value.copyWith(totalPlanned: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $LoadFiguresCopyWith<$Res> get totalCompleted {
    return $LoadFiguresCopyWith<$Res>(_value.totalCompleted, (value) {
      return _then(_value.copyWith(totalCompleted: value) as $Val);
    });
  }
}

abstract class _$$LoadDistributionImplCopyWith<$Res>
    implements $LoadDistributionCopyWith<$Res> {
  factory _$$LoadDistributionImplCopyWith(
    _$LoadDistributionImpl value,
    $Res Function(_$LoadDistributionImpl) then,
  ) = __$$LoadDistributionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    LoadPeriod period,
    DateTime start,
    DateTime end,
    CapacityStatus capacityStatus,
    int? imbalanceThresholdPercent,
    List<MemberLoad> members,
    LoadFigures totalPlanned,
    LoadFigures totalCompleted,
  });

  @override
  $LoadFiguresCopyWith<$Res> get totalPlanned;
  @override
  $LoadFiguresCopyWith<$Res> get totalCompleted;
}

class __$$LoadDistributionImplCopyWithImpl<$Res>
    extends _$LoadDistributionCopyWithImpl<$Res, _$LoadDistributionImpl>
    implements _$$LoadDistributionImplCopyWith<$Res> {
  __$$LoadDistributionImplCopyWithImpl(
    _$LoadDistributionImpl _value,
    $Res Function(_$LoadDistributionImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? start = null,
    Object? end = null,
    Object? capacityStatus = null,
    Object? imbalanceThresholdPercent = freezed,
    Object? members = null,
    Object? totalPlanned = null,
    Object? totalCompleted = null,
  }) {
    return _then(
      _$LoadDistributionImpl(
        period: null == period ? _value.period : period as LoadPeriod,
        start: null == start ? _value.start : start as DateTime,
        end: null == end ? _value.end : end as DateTime,
        capacityStatus: null == capacityStatus
            ? _value.capacityStatus
            : capacityStatus as CapacityStatus,
        imbalanceThresholdPercent: freezed == imbalanceThresholdPercent
            ? _value.imbalanceThresholdPercent
            : imbalanceThresholdPercent as int?,
        members: null == members
            ? _value._members
            : members as List<MemberLoad>,
        totalPlanned: null == totalPlanned
            ? _value.totalPlanned
            : totalPlanned as LoadFigures,
        totalCompleted: null == totalCompleted
            ? _value.totalCompleted
            : totalCompleted as LoadFigures,
      ),
    );
  }
}

class _$LoadDistributionImpl extends _LoadDistribution {
  const _$LoadDistributionImpl({
    required this.period,
    required this.start,
    required this.end,
    required this.capacityStatus,
    required this.imbalanceThresholdPercent,
    required final List<MemberLoad> members,
    required this.totalPlanned,
    required this.totalCompleted,
  }) : _members = members,
       super._();

  @override
  final LoadPeriod period;
  @override
  final DateTime start;
  @override
  final DateTime end;
  @override
  final CapacityStatus capacityStatus;
  @override
  final int? imbalanceThresholdPercent;
  final List<MemberLoad> _members;
  @override
  List<MemberLoad> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  @override
  final LoadFigures totalPlanned;
  @override
  final LoadFigures totalCompleted;

  @override
  String toString() {
    return 'LoadDistribution(period: $period, start: $start, end: $end, capacityStatus: $capacityStatus, imbalanceThresholdPercent: $imbalanceThresholdPercent, members: $members, totalPlanned: $totalPlanned, totalCompleted: $totalCompleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadDistributionImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end) &&
            (identical(other.capacityStatus, capacityStatus) ||
                other.capacityStatus == capacityStatus) &&
            (identical(
                  other.imbalanceThresholdPercent,
                  imbalanceThresholdPercent,
                ) ||
                other.imbalanceThresholdPercent == imbalanceThresholdPercent) &&
            const DeepCollectionEquality().equals(other._members, _members) &&
            (identical(other.totalPlanned, totalPlanned) ||
                other.totalPlanned == totalPlanned) &&
            (identical(other.totalCompleted, totalCompleted) ||
                other.totalCompleted == totalCompleted));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    period,
    start,
    end,
    capacityStatus,
    imbalanceThresholdPercent,
    const DeepCollectionEquality().hash(_members),
    totalPlanned,
    totalCompleted,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadDistributionImplCopyWith<_$LoadDistributionImpl> get copyWith =>
      __$$LoadDistributionImplCopyWithImpl<_$LoadDistributionImpl>(
        this,
        _$identity,
      );
}

abstract class _LoadDistribution extends LoadDistribution {
  const factory _LoadDistribution({
    required final LoadPeriod period,
    required final DateTime start,
    required final DateTime end,
    required final CapacityStatus capacityStatus,
    required final int? imbalanceThresholdPercent,
    required final List<MemberLoad> members,
    required final LoadFigures totalPlanned,
    required final LoadFigures totalCompleted,
  }) = _$LoadDistributionImpl;
  const _LoadDistribution._() : super._();

  @override
  LoadPeriod get period;
  @override
  DateTime get start;
  @override
  DateTime get end;
  @override
  CapacityStatus get capacityStatus;
  @override
  int? get imbalanceThresholdPercent;
  @override
  List<MemberLoad> get members;
  @override
  LoadFigures get totalPlanned;
  @override
  LoadFigures get totalCompleted;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadDistributionImplCopyWith<_$LoadDistributionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
