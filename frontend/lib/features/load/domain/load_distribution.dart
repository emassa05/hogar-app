import 'package:freezed_annotation/freezed_annotation.dart';
import '../../templates/domain/template_entities.dart';
import 'load_figures.dart';
part 'load_distribution.freezed.dart';

enum LoadPeriod { week, month }

@JsonEnum(fieldRename: FieldRename.snake)
enum CapacityStatus { configured, notConfigured }

@freezed
class MemberLoad with _$MemberLoad {
  const factory MemberLoad({
    required UserReference member,
    required int? capacityPercent,
    required LoadFigures planned,
    required LoadFigures completed,
    required LoadFigures previousPlanned,
    required LoadFigures previousCompleted,
    required double? plannedSharePercent,
    required double? completedSharePercent,
    required double? deviationPoints,
    required bool? isImbalanced,
  }) = _MemberLoad;
}

@freezed
class LoadDistribution with _$LoadDistribution {
  const LoadDistribution._();
  const factory LoadDistribution({
    required LoadPeriod period,
    required DateTime start,
    required DateTime end,
    required CapacityStatus capacityStatus,
    required int? imbalanceThresholdPercent,
    required List<MemberLoad> members,
    required LoadFigures totalPlanned,
    required LoadFigures totalCompleted,
  }) = _LoadDistribution;

  bool get isImbalanced =>
      members.any((member) => member.isImbalanced ?? false);

  double plannedShareOf(MemberLoad member) {
    final share = member.plannedSharePercent;
    if (share != null) return share;
    final total = totalPlanned.durationMinutes;
    return total == 0 ? 0 : member.planned.durationMinutes * 100 / total;
  }
}
