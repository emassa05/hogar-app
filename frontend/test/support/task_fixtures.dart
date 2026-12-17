Map<String, dynamic> personJson({
  String id = 'user-1',
  String name = 'Marta',
}) => {
  'user_id': id,
  'display_name': name,
  'avatar': 'indigo',
  'is_active': true,
};

Map<String, dynamic> participationJson({
  String id = 'participation-1',
  Map<String, dynamic>? assignee,
  String status = 'pending',
  int? actualDurationMinutes,
}) => {
  'id': id,
  'assignee': assignee,
  'status': status,
  'completed_at': status == 'completed' ? '2026-12-10T15:00:00Z' : null,
  'actual_duration_minutes': actualDurationMinutes,
};

String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String todayIso() => isoDate(DateTime.now());

Map<String, dynamic> taskJson({
  String id = 'task-1',
  String title = 'Poner la lavadora',
  String status = 'pending',
  String? dueDate,
  String? dueTime = '18:30',
  List<Map<String, dynamic>>? participations,
  int version = 1,
}) => {
  'id': id,
  'household_id': 'household-1',
  'title': title,
  'description': 'Carga de color, programa corto.',
  'category_key': 'laundry',
  'category_name': 'Ropa',
  'activity_key': null,
  'activity_name': null,
  'due_date': dueDate ?? todayIso(),
  'due_time': dueTime,
  'estimated_duration_minutes': 25,
  'effort': 2,
  'mental_load': 3,
  'priority': 'medium',
  'kind': 'individual',
  'status': status,
  'origin': 'manual',
  'participations':
      participations ?? [participationJson(assignee: personJson())],
  'reference_duration_minutes': null,
  'load_share': 1.0,
  'routine_id': null,
  'created_by': personJson(),
  'created_at': '2026-12-01T12:00:00Z',
  'updated_at': '2026-12-01T12:00:00Z',
  'completed_at': status == 'completed' ? '2026-12-10T15:00:00Z' : null,
  'version': version,
};

Map<String, dynamic> taskPageJson(
  List<Map<String, dynamic>> items, {
  String? nextCursor,
}) => {'items': items, 'next_cursor': nextCursor};
