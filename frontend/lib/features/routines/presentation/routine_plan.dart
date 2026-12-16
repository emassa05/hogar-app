import '../../households/domain/household_entities.dart';
import '../../tasks/domain/task_repository.dart';
import '../domain/routine_entities.dart';

const minIntervalDays = 2;
const maxIntervalDays = 365;
const alternatingMembers = 2;

class RoutinePlan {
  const RoutinePlan({
    required this.frequency,
    required this.weekdays,
    required this.intervalDays,
    required this.distribution,
    required this.rotation,
    required this.excluded,
    required this.pair,
    this.endsOn,
    this.fixedMemberId,
  });

  factory RoutinePlan.initial(DateTime startsOn) => RoutinePlan(
    frequency: RoutineFrequency.weekly,
    weekdays: {startsOn.weekday - 1},
    intervalDays: minIntervalDays,
    distribution: RoutineDistribution.fixed,
    rotation: const [],
    excluded: const {},
    pair: const [],
  );

  final RoutineFrequency frequency;
  final Set<int> weekdays;
  final int intervalDays;
  final DateTime? endsOn;
  final RoutineDistribution distribution;
  final List<String> rotation;
  final Set<String> excluded;
  final List<String> pair;
  final String? fixedMemberId;

  RoutinePlan copyWith({
    RoutineFrequency? frequency,
    Set<int>? weekdays,
    int? intervalDays,
    DateTime? Function()? endsOn,
    RoutineDistribution? distribution,
    List<String>? rotation,
    Set<String>? excluded,
    List<String>? pair,
    String? fixedMemberId,
  }) => RoutinePlan(
    frequency: frequency ?? this.frequency,
    weekdays: weekdays ?? this.weekdays,
    intervalDays: intervalDays ?? this.intervalDays,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    distribution: distribution ?? this.distribution,
    rotation: rotation ?? this.rotation,
    excluded: excluded ?? this.excluded,
    pair: pair ?? this.pair,
    fixedMemberId: fixedMemberId ?? this.fixedMemberId,
  );

  RoutinePlan withMembers(HouseholdDetail household) {
    if (rotation.isNotEmpty) return this;
    final members = household.members.map((member) => member.userId).toList();
    final isAdmin = household.myRole == MemberRole.admin;
    return copyWith(
      rotation: members,
      distribution: isAdmin && members.length >= alternatingMembers
          ? RoutineDistribution.rotating
          : RoutineDistribution.fixed,
    );
  }

  List<String> get rotatingMembers => [
    for (final id in rotation)
      if (!excluded.contains(id)) id,
  ];

  List<String> memberIds(String myUserId) => switch (distribution) {
    RoutineDistribution.rotating => rotatingMembers,
    RoutineDistribution.alternating => pair,
    RoutineDistribution.fixed => [fixedMemberId ?? myUserId],
    RoutineDistribution.free => const [],
  };

  bool get hasValidDays =>
      frequency != RoutineFrequency.weekly || weekdays.isNotEmpty;

  bool get hasValidMembers => switch (distribution) {
    RoutineDistribution.rotating =>
      rotatingMembers.length >= alternatingMembers,
    RoutineDistribution.alternating => pair.length == alternatingMembers,
    RoutineDistribution.fixed || RoutineDistribution.free => true,
  };

  bool get isValid => hasValidDays && hasValidMembers;

  RoutineDraft draft(TaskDetails details, String myUserId) => RoutineDraft(
    details: details,
    frequency: frequency,
    weekdays: weekdays,
    intervalDays: frequency == RoutineFrequency.interval ? intervalDays : null,
    endsOn: endsOn,
    distribution: distribution,
    memberIds: memberIds(myUserId),
  );
}
