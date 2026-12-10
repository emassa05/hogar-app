part of 'load_figures_dto.dart';

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LoadFiguresDto _$LoadFiguresDtoFromJson(Map<String, dynamic> json) {
  return _LoadFiguresDto.fromJson(json);
}

mixin _$LoadFiguresDto {
  int get taskCount => throw _privateConstructorUsedError;
  int get occurrenceCount => throw _privateConstructorUsedError;
  int get durationMinutes => throw _privateConstructorUsedError;
  int get effortPoints => throw _privateConstructorUsedError;
  int get mentalLoadPoints => throw _privateConstructorUsedError;
  double? get loadIndex => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  @JsonKey(includeFromJson: false, includeToJson: false)
  $LoadFiguresDtoCopyWith<LoadFiguresDto> get copyWith =>
      throw _privateConstructorUsedError;
}

abstract class $LoadFiguresDtoCopyWith<$Res> {
  factory $LoadFiguresDtoCopyWith(
    LoadFiguresDto value,
    $Res Function(LoadFiguresDto) then,
  ) = _$LoadFiguresDtoCopyWithImpl<$Res, LoadFiguresDto>;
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

class _$LoadFiguresDtoCopyWithImpl<$Res, $Val extends LoadFiguresDto>
    implements $LoadFiguresDtoCopyWith<$Res> {
  _$LoadFiguresDtoCopyWithImpl(this._value, this._then);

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

abstract class _$$LoadFiguresDtoImplCopyWith<$Res>
    implements $LoadFiguresDtoCopyWith<$Res> {
  factory _$$LoadFiguresDtoImplCopyWith(
    _$LoadFiguresDtoImpl value,
    $Res Function(_$LoadFiguresDtoImpl) then,
  ) = __$$LoadFiguresDtoImplCopyWithImpl<$Res>;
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

class __$$LoadFiguresDtoImplCopyWithImpl<$Res>
    extends _$LoadFiguresDtoCopyWithImpl<$Res, _$LoadFiguresDtoImpl>
    implements _$$LoadFiguresDtoImplCopyWith<$Res> {
  __$$LoadFiguresDtoImplCopyWithImpl(
    _$LoadFiguresDtoImpl _value,
    $Res Function(_$LoadFiguresDtoImpl) _then,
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
      _$LoadFiguresDtoImpl(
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

@JsonSerializable(fieldRename: FieldRename.snake)
class _$LoadFiguresDtoImpl extends _LoadFiguresDto {
  const _$LoadFiguresDtoImpl({
    required this.taskCount,
    required this.occurrenceCount,
    required this.durationMinutes,
    required this.effortPoints,
    required this.mentalLoadPoints,
    required this.loadIndex,
  }) : super._();

  factory _$LoadFiguresDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$LoadFiguresDtoImplFromJson(json);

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
    return 'LoadFiguresDto(taskCount: $taskCount, occurrenceCount: $occurrenceCount, durationMinutes: $durationMinutes, effortPoints: $effortPoints, mentalLoadPoints: $mentalLoadPoints, loadIndex: $loadIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadFiguresDtoImpl &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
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
  _$$LoadFiguresDtoImplCopyWith<_$LoadFiguresDtoImpl> get copyWith =>
      __$$LoadFiguresDtoImplCopyWithImpl<_$LoadFiguresDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LoadFiguresDtoImplToJson(this);
  }
}

abstract class _LoadFiguresDto extends LoadFiguresDto {
  const factory _LoadFiguresDto({
    required final int taskCount,
    required final int occurrenceCount,
    required final int durationMinutes,
    required final int effortPoints,
    required final int mentalLoadPoints,
    required final double? loadIndex,
  }) = _$LoadFiguresDtoImpl;
  const _LoadFiguresDto._() : super._();

  factory _LoadFiguresDto.fromJson(Map<String, dynamic> json) =
      _$LoadFiguresDtoImpl.fromJson;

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
  _$$LoadFiguresDtoImplCopyWith<_$LoadFiguresDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
