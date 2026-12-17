import '../../tasks/domain/task_repository.dart';

enum RoutineFrequency { daily, weekly, interval, monthly }

enum RoutineDistribution { rotating, alternating, fixed, free }

class Routine {
  const Routine({
    required this.id,
    required this.title,
    required this.recurrenceLabel,
    required this.version,
    this.nextOccurrenceOn,
  });

  factory Routine.fromJson(Map<String, dynamic> json) => Routine(
    id: json['id'] as String,
    title: json['title'] as String,
    recurrenceLabel: json['recurrence_label'] as String,
    version: json['version'] as int,
    nextOccurrenceOn: json['next_occurrence_on'] == null
        ? null
        : DateTime.parse(json['next_occurrence_on'] as String),
  );

  final String id;
  final String title;
  final String recurrenceLabel;
  final int version;
  final DateTime? nextOccurrenceOn;
}

class RoutineDraft {
  const RoutineDraft({
    required this.details,
    required this.frequency,
    required this.distribution,
    this.weekdays = const {},
    this.intervalDays,
    this.endsOn,
    this.memberIds = const [],
  });

  final TaskDetails details;
  final RoutineFrequency frequency;
  final Set<int> weekdays;
  final int? intervalDays;
  final DateTime? endsOn;
  final RoutineDistribution distribution;
  final List<String> memberIds;

  Map<String, dynamic> toRequest() {
    final task = details.toRequest();
    return {
      'title': task['title'],
      'description': task['description'],
      'category_key': task['category_key'],
      'due_time': task['due_time'],
      'estimated_duration_minutes': task['estimated_duration_minutes'],
      'effort': task['effort'],
      'mental_load': task['mental_load'],
      'priority': task['priority'],
      'recurrence': _recurrence,
      'starts_on': task['due_date'],
      'ends_on': endsOn == null ? null : formatLocalDate(endsOn!),
      'assignment': {
        'mode': switch (distribution) {
          RoutineDistribution.rotating ||
          RoutineDistribution.alternating => 'rotating',
          RoutineDistribution.fixed => 'fixed',
          RoutineDistribution.free => 'free',
        },
        'member_ids': distribution == RoutineDistribution.free
            ? const <String>[]
            : memberIds,
      },
    };
  }

  Map<String, dynamic> get _recurrence => switch (frequency) {
    RoutineFrequency.daily => {'frequency': 'daily'},
    RoutineFrequency.weekly => {
      'frequency': 'weekly',
      'weekdays': weekdays.toList()..sort(),
    },
    RoutineFrequency.interval => {
      'frequency': 'interval',
      'interval_days': intervalDays,
    },
    RoutineFrequency.monthly => {
      'frequency': 'monthly',
      'day_of_month': details.dueDate.day,
    },
  };
}
