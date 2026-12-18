import 'package:freezed_annotation/freezed_annotation.dart';
import '../../tasks/domain/task_entities.dart';
import '../../templates/domain/template_entities.dart';
part 'load_breakdown.freezed.dart';

@freezed
class LoadBreakdownItem with _$LoadBreakdownItem {
  const LoadBreakdownItem._();
  const factory LoadBreakdownItem({
    required String taskId,
    required String title,
    required String categoryName,
    required DateTime date,
    required double durationMinutes,
    required int effort,
    required int mentalLoad,
    required double loadShare,
    required TaskPriority priority,
  }) = _LoadBreakdownItem;

  double get loadIndex =>
      durationMinutes * (effort + mentalLoad) / 2 * loadShare;
}

@freezed
class MemberLoadBreakdown with _$MemberLoadBreakdown {
  const MemberLoadBreakdown._();
  const factory MemberLoadBreakdown({
    required UserReference member,
    required List<LoadBreakdownItem> items,
  }) = _MemberLoadBreakdown;

  double get _shares => items.fold(0, (sum, item) => sum + item.loadShare);

  double? get averageEffort => _shares == 0
      ? null
      : items.fold<double>(
              0,
              (sum, item) => sum + item.effort * item.loadShare,
            ) /
            _shares;

  double? get averageMentalLoad => _shares == 0
      ? null
      : items.fold<double>(
              0,
              (sum, item) => sum + item.mentalLoad * item.loadShare,
            ) /
            _shares;

  List<LoadBreakdownItem> get heaviest =>
      [...items]..sort((a, b) => b.loadIndex.compareTo(a.loadIndex));
}
