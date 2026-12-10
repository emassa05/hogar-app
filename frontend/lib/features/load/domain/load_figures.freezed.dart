part of 'load_figures.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

mixin _$LoadFigures {
  int get taskCount => throw _privateConstructorUsedError;
  int get occurrenceCount => throw _privateConstructorUsedError;
  int get durationMinutes => throw _privateConstructorUsedError;
  int get effortPoints => throw _privateConstructorUsedError;
  int get mentalLoadPoints => throw _privateConstructorUsedError;
  double? get loadIndex => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadFiguresCopyWith<LoadFigures> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadFiguresCopyWith<$Res> {
  factory $LoadFiguresCopyWith(
    LoadFigures value,
    $Res Function(LoadFigures) then,
  ) = _$LoadFiguresCopyWithImpl<$Res, LoadFigures>;
  @useResult
  $Res call({
    int taskCount,
    int occurrenceCount,
    int durationMinutes,
    int effortPoints,
    int mentalLoadPoints,
    double? loadIndex,
  });
}

class _$LoadFiguresCopyWithImpl<$Res, $Val extends LoadFigures>
    implements $LoadFiguresCopyWith<$Res> {
  _$LoadFiguresCopyWithImpl(this._value, this._then);

  final $Val _value;
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskCount = null,
    Object? occurrenceCount = null,
    Object? durationMinutes = null,
    Object? effortPoints = null,
    Object? mentalLoadPoints = null,
    Object? loadIndex = freezed,
  }) {
    return _then(
      _value.copyWith(
            taskCount: null == taskCount ? _value.taskCount : taskCount as int,
            occurrenceCount: null == occurrenceCount
                ? _value.occurrenceCount
                : occurrenceCount as int,
            durationMinutes: null == durationMinutes
                ? _value.durationMinutes
                : durationMinutes as int,
            effortPoints: null == effortPoints
                ? _value.effortPoints
                : effortPoints as int,
            mentalLoadPoints: null == mentalLoadPoints
                ? _value.mentalLoadPoints
                : mentalLoadPoints as int,
            loadIndex: freezed == loadIndex
                ? _value.loadIndex
                : loadIndex as double?,
          )
          as $Val,
    );
  }
}

abstract class _$$LoadFiguresImplCopyWith<$Res>
    implements $LoadFiguresCopyWith<$Res> {
  factory _$$LoadFiguresImplCopyWith(
    _$LoadFiguresImpl value,
    $Res Function(_$LoadFiguresImpl) then,
  ) = __$$LoadFiguresImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int taskCount,
    int occurrenceCount,
    int durationMinutes,
    int effortPoints,
    int mentalLoadPoints,
    double? loadIndex,
  });
}

class __$$LoadFiguresImplCopyWithImpl<$Res>
    extends _$LoadFiguresCopyWithImpl<$Res, _$LoadFiguresImpl>
    implements _$$LoadFiguresImplCopyWith<$Res> {
  __$$LoadFiguresImplCopyWithImpl(
    _$LoadFiguresImpl _value,
    $Res Function(_$LoadFiguresImpl) _then,
  ) : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? taskCount = null,
    Object? occurrenceCount = null,
    Object? durationMinutes = null,
    Object? effortPoints = null,
    Object? mentalLoadPoints = null,
    Object? loadIndex = freezed,
  }) {
    return _then(
      _$LoadFiguresImpl(
        taskCount: null == taskCount ? _value.taskCount : taskCount as int,
        occurrenceCount: null == occurrenceCount
            ? _value.occurrenceCount
            : occurrenceCount as int,
        durationMinutes: null == durationMinutes
            ? _value.durationMinutes
            : durationMinutes as int,
        effortPoints: null == effortPoints
            ? _value.effortPoints
            : effortPoints as int,
        mentalLoadPoints: null == mentalLoadPoints
            ? _value.mentalLoadPoints
            : mentalLoadPoints as int,
        loadIndex: freezed == loadIndex
            ? _value.loadIndex
            : loadIndex as double?,
      ),
    );
  }
}

class _$LoadFiguresImpl implements _LoadFigures {
  const _$LoadFiguresImpl({
    required this.taskCount,
    required this.occurrenceCount,
    required this.durationMinutes,
    required this.effortPoints,
    required this.mentalLoadPoints,
    required this.loadIndex,
  });

  @override
  final int taskCount;
  @override
  final int occurrenceCount;
  @override
  final int durationMinutes;
  @override
  final int effortPoints;
  @override
  final int mentalLoadPoints;
  @override
  final double? loadIndex;

  @override
  String toString() {
    return 'LoadFigures(taskCount: $taskCount, occurrenceCount: $occurrenceCount, durationMinutes: $durationMinutes, effortPoints: $effortPoints, mentalLoadPoints: $mentalLoadPoints, loadIndex: $loadIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadFiguresImpl &&
            (identical(other.taskCount, taskCount) ||
                other.taskCount == taskCount) &&
            (identical(other.occurrenceCount, occurrenceCount) ||
                other.occurrenceCount == occurrenceCount) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.effortPoints, effortPoints) ||
                other.effortPoints == effortPoints) &&
            (identical(other.mentalLoadPoints, mentalLoadPoints) ||
                other.mentalLoadPoints == mentalLoadPoints) &&
            (identical(other.loadIndex, loadIndex) ||
                other.loadIndex == loadIndex));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    taskCount,
    occurrenceCount,
    durationMinutes,
    effortPoints,
    mentalLoadPoints,
    loadIndex,
  );

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadFiguresImplCopyWith<_$LoadFiguresImpl> get copyWith =>
      __$$LoadFiguresImplCopyWithImpl<_$LoadFiguresImpl>(this, _$identity);
}

abstract class _LoadFigures implements LoadFigures {
  const factory _LoadFigures({
    required final int taskCount,
    required final int occurrenceCount,
    required final int durationMinutes,
    required final int effortPoints,
    required final int mentalLoadPoints,
    required final double? loadIndex,
  }) = _$LoadFiguresImpl;

  @override
  int get taskCount;
  @override
  int get occurrenceCount;
  @override
  int get durationMinutes;
  @override
  int get effortPoints;
  @override
  int get mentalLoadPoints;
  @override
  double? get loadIndex;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LoadFiguresImplCopyWith<_$LoadFiguresImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
