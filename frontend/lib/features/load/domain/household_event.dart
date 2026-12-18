import 'package:freezed_annotation/freezed_annotation.dart';
import '../../tasks/domain/task_entities.dart';
import '../../templates/domain/template_entities.dart';
part 'household_event.freezed.dart';

enum ActivityKind {
  completions({TaskEventType.completed}),
  assignments({
    TaskEventType.assigned,
    TaskEventType.taken,
    TaskEventType.released,
    TaskEventType.swapped,
    TaskEventType.handedOver,
  }),
  changes({
    TaskEventType.created,
    TaskEventType.updated,
    TaskEventType.deleted,
    TaskEventType.commentModerated,
  });

  const ActivityKind(this.types);
  final Set<TaskEventType> types;
}

@freezed
class HouseholdEvent with _$HouseholdEvent {
  const factory HouseholdEvent({
    required String id,
    required TaskEventType type,
    required UserReference? actor,
    required DateTime occurredAt,
    required String taskTitle,
    required bool taskDeleted,
  }) = _HouseholdEvent;
}

@freezed
class HouseholdEventPage with _$HouseholdEventPage {
  const factory HouseholdEventPage({
    required List<HouseholdEvent> items,
    required String? nextCursor,
  }) = _HouseholdEventPage;
}
