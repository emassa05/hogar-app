import 'package:freezed_annotation/freezed_annotation.dart';
import '../../templates/domain/template_entities.dart';
import 'load_figures.dart';
part 'load_statistics.freezed.dart';

@freezed
class MemberStatistics with _$MemberStatistics {
  const factory MemberStatistics({
    required UserReference member,
    required int completedCount,
    required int overdueCount,
    required int reassignedCount,
    required int unplannedCount,
    required LoadFigures planned,
    required LoadFigures completed,
    required int? capacityPercent,
  }) = _MemberStatistics;
}

@freezed
class StatisticsPoint with _$StatisticsPoint {
  const StatisticsPoint._();
  const factory StatisticsPoint({
    required DateTime start,
    required DateTime end,
    required List<MemberStatistics> members,
  }) = _StatisticsPoint;

  int get plannedMinutes =>
      members.fold(0, (sum, member) => sum + member.planned.durationMinutes);

  int count(int Function(MemberStatistics) of) =>
      members.fold(0, (sum, member) => sum + of(member));

  double? get imbalance {
    final total = plannedMinutes;
    double? worst;
    for (final member in members) {
      final capacity = member.capacityPercent;
      if (capacity == null || total == 0) continue;
      final deviation =
          (member.planned.durationMinutes * 100 / total - capacity).abs();
      if (worst == null || deviation > worst) worst = deviation;
    }
    return worst;
  }
}

@freezed
class LoadStatistics with _$LoadStatistics {
  const factory LoadStatistics({
    required DateTime start,
    required DateTime end,
    required List<MemberStatistics> members,
    required List<StatisticsPoint> series,
  }) = _LoadStatistics;
}
