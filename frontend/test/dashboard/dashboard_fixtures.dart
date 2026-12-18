import '../support/n2_fixtures.dart';

String localDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

Map<String, dynamic> figuresJson({
  int tasks = 10,
  int occurrences = 10,
  int minutes = 280,
}) => {
  'task_count': tasks,
  'occurrence_count': occurrences,
  'duration_minutes': minutes,
  'effort_points': 21,
  'mental_load_points': 14,
  'load_index': null,
};

Map<String, dynamic> taskJson({
  String id = 'task-1',
  String title = 'Poner la lavadora',
  String category = 'cleaning',
  DateTime? due,
  String? time = '18:30',
  int minutes = 25,
  String status = 'pending',
  String origin = 'routine',
  bool free = false,
}) => {
  'id': id,
  'household_id': 'household-1',
  'title': title,
  'description': null,
  'category_key': category,
  'category_name': 'Limpieza',
  'activity_key': null,
  'activity_name': null,
  'due_date': localDate(due ?? DateTime.now()),
  'due_time': time,
  'estimated_duration_minutes': minutes,
  'effort': 3,
  'mental_load': 2,
  'priority': 'medium',
  'kind': 'individual',
  'status': status,
  'origin': origin,
  'participations': [
    {
      'id': 'participation-$id',
      'assignee': free
          ? null
          : {
              'user_id': 'user-1',
              'display_name': 'Marta',
              'avatar': 'indigo',
              'is_active': true,
            },
      'status': status,
      'completed_at': null,
      'actual_duration_minutes': null,
    },
  ],
  'reference_duration_minutes': null,
  'load_share': 1,
  'routine_id': null,
  'performed_on': null,
  'created_by': {
    'user_id': 'user-1',
    'display_name': 'Marta',
    'avatar': 'indigo',
    'is_active': true,
  },
  'created_at': '2026-10-04T12:00:00Z',
  'updated_at': '2026-10-04T12:00:00Z',
  'completed_at': null,
  'version': 1,
};

Map<String, dynamic> dashboardJson({
  List<Map<String, dynamic>> overdue = const [],
  List<Map<String, dynamic>> today = const [],
  List<Map<String, dynamic>> available = const [],
  int? capacity = 30,
  String role = 'admin',
}) => {
  'household': {...summaryJson(), 'my_role': role},
  'week': {'start': '2026-12-07', 'end': '2026-12-13'},
  'my_load': {
    'capacity_percent': capacity,
    'planned': figuresJson(),
    'completed': figuresJson(tasks: 7, occurrences: 7, minutes: 200),
  },
  'overdue': overdue,
  'today': today,
  'available': available,
};
