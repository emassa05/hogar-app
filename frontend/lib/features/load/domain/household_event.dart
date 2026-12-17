import 'package:freezed_annotation/freezed_annotation.dart';
import '../../templates/domain/template_entities.dart';
part 'household_event.freezed.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum HouseholdEventType {
  created,
  updated,
  assigned,
  taken,
  released,
  completed,
  swapped,
  handedOver,
  deleted,
  commentModerated,
  unknown,
}

enum ActivityKind {
  completions({HouseholdEventType.completed}),
  assignments({
    HouseholdEventType.assigned,
    HouseholdEventType.taken,
    HouseholdEventType.released,
    HouseholdEventType.swapped,
    HouseholdEventType.handedOver,
  }),
  changes({
    HouseholdEventType.created,
    HouseholdEventType.updated,
    HouseholdEventType.deleted,
    HouseholdEventType.commentModerated,
  });

  const ActivityKind(this.types);
  final Set<HouseholdEventType> types;
}

@freezed
class HouseholdEvent with _$HouseholdEvent {
  const factory HouseholdEvent({
    required String id,
    required HouseholdEventType type,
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
