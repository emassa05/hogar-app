part of 'load_statistics.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$MemberStatistics {
  UserReference get member => throw _privateConstructorUsedError;
  int get completedCount => throw _privateConstructorUsedError;
  int get overdueCount => throw _privateConstructorUsedError;
  int get reassignedCount => throw _privateConstructorUsedError;
  int get unplannedCount => throw _privateConstructorUsedError;
  LoadFigures get planned => throw _privateConstructorUsedError;
  LoadFigures get completed => throw _privateConstructorUsedError;
  int? get capacityPercent => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemberStatisticsCopyWith<MemberStatistics> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $MemberStatisticsCopyWith<$Res> {
  factory $MemberStatisticsCopyWith(
    MemberStatistics value,
    $Res Function(MemberStatistics) then,
  ) = _$MemberStatisticsCopyWithImpl<$Res, MemberStatistics>;
  @useResult
  $Res call({
    UserReference member,
    int completedCount,
    int overdueCount,
    int reassignedCount,
    int unplannedCount,
    LoadFigures planned,
    LoadFigures completed,
    int? capacityPercent,
  });

  $UserReferenceCopyWith<$Res> get member;
  $LoadFiguresCopyWith<$Res> get planned;
  $LoadFiguresCopyWith<$Res> get completed;
}

class _$MemberStatisticsCopyWithImpl<$Res, $Val extends MemberStatistics>
    implements $MemberStatisticsCopyWith<$Res> {
  _$MemberStatisticsCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? completedCount = null,
    Object? overdueCount = null,
    Object? reassignedCount = null,
    Object? unplannedCount = null,
    Object? planned = null,
    Object? completed = null,
    Object? capacityPercent = freezed,
  }) {
    return _then(
      _value.copyWith(
            member: null == member ? _value.member : member as UserReference,
            completedCount: null == completedCount
                ? _value.completedCount
                : completedCount as int,
            overdueCount: null == overdueCount
                ? _value.overdueCount
                : overdueCount as int,
            reassignedCount: null == reassignedCount
                ? _value.reassignedCount
                : reassignedCount as int,
            unplannedCount: null == unplannedCount
                ? _value.unplannedCount
                : unplannedCount as int,
            planned: null == planned ? _value.planned : planned as LoadFigures,
            completed: null == completed
                ? _value.completed
                : completed as LoadFigures,
            capacityPercent: freezed == capacityPercent
                ? _value.capacityPercent
                : capacityPercent as int?,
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
}

abstract class _$$MemberStatisticsImplCopyWith<$Res>
    implements $MemberStatisticsCopyWith<$Res> {
  factory _$$MemberStatisticsImplCopyWith(
    _$MemberStatisticsImpl value,
    $Res Function(_$MemberStatisticsImpl) then,
  ) = __$$MemberStatisticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    UserReference member,
    int completedCount,
    int overdueCount,
    int reassignedCount,
    int unplannedCount,
    LoadFigures planned,
    LoadFigures completed,
    int? capacityPercent,
  });

  @override
  $UserReferenceCopyWith<$Res> get member;
  @override
  $LoadFiguresCopyWith<$Res> get planned;
  @override
  $LoadFiguresCopyWith<$Res> get completed;
}

class __$$MemberStatisticsImplCopyWithImpl<$Res>
    extends _$MemberStatisticsCopyWithImpl<$Res, _$MemberStatisticsImpl>
    implements _$$MemberStatisticsImplCopyWith<$Res> {
  __$$MemberStatisticsImplCopyWithImpl(
    _$MemberStatisticsImpl _value,
    $Res Function(_$MemberStatisticsImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? member = null,
    Object? completedCount = null,
    Object? overdueCount = null,
    Object? reassignedCount = null,
    Object? unplannedCount = null,
    Object? planned = null,
    Object? completed = null,
    Object? capacityPercent = freezed,
  }) {
    return _then(
      _$MemberStatisticsImpl(
        member: null == member ? _value.member : member as UserReference,
        completedCount: null == completedCount
            ? _value.completedCount
            : completedCount as int,
        overdueCount: null == overdueCount
            ? _value.overdueCount
            : overdueCount as int,
        reassignedCount: null == reassignedCount
            ? _value.reassignedCount
            : reassignedCount as int,
        unplannedCount: null == unplannedCount
            ? _value.unplannedCount
            : unplannedCount as int,
        planned: null == planned ? _value.planned : planned as LoadFigures,
        completed: null == completed
            ? _value.completed
            : completed as LoadFigures,
        capacityPercent: freezed == capacityPercent
            ? _value.capacityPercent
            : capacityPercent as int?,
      ),
    );
  }
}

class _$MemberStatisticsImpl implements _MemberStatistics {
  const _$MemberStatisticsImpl({
    required this.member,
    required this.completedCount,
    required this.overdueCount,
    required this.reassignedCount,
    required this.unplannedCount,
    required this.planned,
    required this.completed,
    required this.capacityPercent,
  });

  @override
  final UserReference member;
  @override
  final int completedCount;
  @override
  final int overdueCount;
  @override
  final int reassignedCount;
  @override
  final int unplannedCount;
  @override
  final LoadFigures planned;
  @override
  final LoadFigures completed;
  @override
  final int? capacityPercent;

  @override
  String toString() {
    return 'MemberStatistics(member: $member, completedCount: $completedCount, overdueCount: $overdueCount, reassignedCount: $reassignedCount, unplannedCount: $unplannedCount, planned: $planned, completed: $completed, capacityPercent: $capacityPercent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemberStatisticsImpl &&
            (identical(other.member, member) || other.member == member) &&
            (identical(other.completedCount, completedCount) ||
                other.completedCount == completedCount) &&
            (identical(other.overdueCount, overdueCount) ||
                other.overdueCount == overdueCount) &&
            (identical(other.reassignedCount, reassignedCount) ||
                other.reassignedCount == reassignedCount) &&
            (identical(other.unplannedCount, unplannedCount) ||
                other.unplannedCount == unplannedCount) &&
            (identical(other.planned, planned) || other.planned == planned) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            (identical(other.capacityPercent, capacityPercent) ||
                other.capacityPercent == capacityPercent));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    member,
    completedCount,
    overdueCount,
    reassignedCount,
    unplannedCount,
    planned,
    completed,
    capacityPercent,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemberStatisticsImplCopyWith<_$MemberStatisticsImpl> get copyWith =>
      __$$MemberStatisticsImplCopyWithImpl<_$MemberStatisticsImpl>(
        this,
        _$identity,
      );
}

abstract class _MemberStatistics implements MemberStatistics {
  const factory _MemberStatistics({
    required final UserReference member,
    required final int completedCount,
    required final int overdueCount,
    required final int reassignedCount,
    required final int unplannedCount,
    required final LoadFigures planned,
    required final LoadFigures completed,
    required final int? capacityPercent,
  }) = _$MemberStatisticsImpl;

  @override
  UserReference get member;
  @override
  int get completedCount;
  @override
  int get overdueCount;
  @override
  int get reassignedCount;
  @override
  int get unplannedCount;
  @override
  LoadFigures get planned;
  @override
  LoadFigures get completed;
  @override
  int? get capacityPercent;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemberStatisticsImplCopyWith<_$MemberStatisticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$StatisticsPoint {
  DateTime get start => throw _privateConstructorUsedError;
  DateTime get end => throw _privateConstructorUsedError;
  List<MemberStatistics> get members => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $StatisticsPointCopyWith<StatisticsPoint> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $StatisticsPointCopyWith<$Res> {
  factory $StatisticsPointCopyWith(
    StatisticsPoint value,
    $Res Function(StatisticsPoint) then,
  ) = _$StatisticsPointCopyWithImpl<$Res, StatisticsPoint>;
  @useResult
  $Res call({DateTime start, DateTime end, List<MemberStatistics> members});
}

class _$StatisticsPointCopyWithImpl<$Res, $Val extends StatisticsPoint>
    implements $StatisticsPointCopyWith<$Res> {
  _$StatisticsPointCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? start = null,
    Object? end = null,
    Object? members = null,
  }) {
    return _then(
      _value.copyWith(
            start: null == start ? _value.start : start as DateTime,
            end: null == end ? _value.end : end as DateTime,
            members: null == members
                ? _value.members
                : members as List<MemberStatistics>,
          )
          as $Val,
    );
  }
}

abstract class _$$StatisticsPointImplCopyWith<$Res>
    implements $StatisticsPointCopyWith<$Res> {
  factory _$$StatisticsPointImplCopyWith(
    _$StatisticsPointImpl value,
    $Res Function(_$StatisticsPointImpl) then,
  ) = __$$StatisticsPointImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime start, DateTime end, List<MemberStatistics> members});
}

class __$$StatisticsPointImplCopyWithImpl<$Res>
    extends _$StatisticsPointCopyWithImpl<$Res, _$StatisticsPointImpl>
    implements _$$StatisticsPointImplCopyWith<$Res> {
  __$$StatisticsPointImplCopyWithImpl(
    _$StatisticsPointImpl _value,
    $Res Function(_$StatisticsPointImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? start = null,
    Object? end = null,
    Object? members = null,
  }) {
    return _then(
      _$StatisticsPointImpl(
        start: null == start ? _value.start : start as DateTime,
        end: null == end ? _value.end : end as DateTime,
        members: null == members
            ? _value._members
            : members as List<MemberStatistics>,
      ),
    );
  }
}

class _$StatisticsPointImpl extends _StatisticsPoint {
  const _$StatisticsPointImpl({
    required this.start,
    required this.end,
    required final List<MemberStatistics> members,
  }) : _members = members,
       super._();

  @override
  final DateTime start;
  @override
  final DateTime end;
  final List<MemberStatistics> _members;
  @override
  List<MemberStatistics> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  @override
  String toString() {
    return 'StatisticsPoint(start: $start, end: $end, members: $members)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StatisticsPointImpl &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end) &&
            const DeepCollectionEquality().equals(other._members, _members));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    start,
    end,
    const DeepCollectionEquality().hash(_members),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StatisticsPointImplCopyWith<_$StatisticsPointImpl> get copyWith =>
      __$$StatisticsPointImplCopyWithImpl<_$StatisticsPointImpl>(
        this,
        _$identity,
      );
}

abstract class _StatisticsPoint extends StatisticsPoint {
  const factory _StatisticsPoint({
    required final DateTime start,
    required final DateTime end,
    required final List<MemberStatistics> members,
  }) = _$StatisticsPointImpl;
  const _StatisticsPoint._() : super._();

  @override
  DateTime get start;
  @override
  DateTime get end;
  @override
  List<MemberStatistics> get members;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StatisticsPointImplCopyWith<_$StatisticsPointImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

mixin _$LoadStatistics {
  DateTime get start => throw _privateConstructorUsedError;
  DateTime get end => throw _privateConstructorUsedError;
  List<MemberStatistics> get members => throw _privateConstructorUsedError;
  List<StatisticsPoint> get series => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadStatisticsCopyWith<LoadStatistics> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadStatisticsCopyWith<$Res> {
  factory $LoadStatisticsCopyWith(
    LoadStatistics value,
    $Res Function(LoadStatistics) then,
  ) = _$LoadStatisticsCopyWithImpl<$Res, LoadStatistics>;
  @useResult
  $Res call({
    DateTime start,
    DateTime end,
    List<MemberStatistics> members,
    List<StatisticsPoint> series,
  });
}

class _$LoadStatisticsCopyWithImpl<$Res, $Val extends LoadStatistics>
    implements $LoadStatisticsCopyWith<$Res> {
  _$LoadStatisticsCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? start = null,
    Object? end = null,
    Object? members = null,
    Object? series = null,
  }) {
    return _then(
      _value.copyWith(
            start: null == start ? _value.start : start as DateTime,
            end: null == end ? _value.end : end as DateTime,
            members: null == members
                ? _value.members
                : members as List<MemberStatistics>,
            series: null == series
                ? _value.series
                : series as List<StatisticsPoint>,
          )
          as $Val,
    );
  }
}

abstract class _$$LoadStatisticsImplCopyWith<$Res>
    implements $LoadStatisticsCopyWith<$Res> {
  factory _$$LoadStatisticsImplCopyWith(
    _$LoadStatisticsImpl value,
    $Res Function(_$LoadStatisticsImpl) then,
  ) = __$$LoadStatisticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    DateTime start,
    DateTime end,
    List<MemberStatistics> members,
    List<StatisticsPoint> series,
  });
}

class __$$LoadStatisticsImplCopyWithImpl<$Res>
    extends _$LoadStatisticsCopyWithImpl<$Res, _$LoadStatisticsImpl>
    implements _$$LoadStatisticsImplCopyWith<$Res> {
  __$$LoadStatisticsImplCopyWithImpl(
    _$LoadStatisticsImpl _value,
    $Res Function(_$LoadStatisticsImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? start = null,
    Object? end = null,
    Object? members = null,
    Object? series = null,
  }) {
    return _then(
      _$LoadStatisticsImpl(
        start: null == start ? _value.start : start as DateTime,
        end: null == end ? _value.end : end as DateTime,
        members: null == members
            ? _value._members
            : members as List<MemberStatistics>,
        series: null == series
            ? _value._series
            : series as List<StatisticsPoint>,
      ),
    );
  }
}

class _$LoadStatisticsImpl implements _LoadStatistics {
  const _$LoadStatisticsImpl({
    required this.start,
    required this.end,
    required final List<MemberStatistics> members,
    required final List<StatisticsPoint> series,
  }) : _members = members,
       _series = series;

  @override
  final DateTime start;
  @override
  final DateTime end;
  final List<MemberStatistics> _members;
  @override
  List<MemberStatistics> get members {
    if (_members is EqualUnmodifiableListView) return _members;
    return EqualUnmodifiableListView(_members);
  }

  final List<StatisticsPoint> _series;
  @override
  List<StatisticsPoint> get series {
    if (_series is EqualUnmodifiableListView) return _series;
    return EqualUnmodifiableListView(_series);
  }

  @override
  String toString() {
    return 'LoadStatistics(start: $start, end: $end, members: $members, series: $series)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadStatisticsImpl &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end) &&
            const DeepCollectionEquality().equals(other._members, _members) &&
            const DeepCollectionEquality().equals(other._series, _series));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    start,
    end,
    const DeepCollectionEquality().hash(_members),
    const DeepCollectionEquality().hash(_series),
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadStatisticsImplCopyWith<_$LoadStatisticsImpl> get copyWith =>
      __$$LoadStatisticsImplCopyWithImpl<_$LoadStatisticsImpl>(
        this,
        _$identity,
      );
}

abstract class _LoadStatistics implements LoadStatistics {
  const factory _LoadStatistics({
    required final DateTime start,
    required final DateTime end,
    required final List<MemberStatistics> members,
    required final List<StatisticsPoint> series,
  }) = _$LoadStatisticsImpl;

  @override
  DateTime get start;
  @override
  DateTime get end;
  @override
  List<MemberStatistics> get members;
  @override
  List<StatisticsPoint> get series;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadStatisticsImplCopyWith<_$LoadStatisticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
