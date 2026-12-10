Map<String, dynamic> notificationJson({
  String id = 'notification-1',
  String type = 'task_due',
  String title = 'Tarea atrasada',
  String body = '«Sacar el reciclaje» venció ayer a las 19:00.',
  String? readAt,
  DateTime? createdAt,
}) => {
  'id': id,
  'type': type,
  'household_id': 'household-1',
  'title': title,
  'body': body,
  'data': {'task_id': 'task-1'},
  'read_at': readAt,
  'created_at': (createdAt ?? DateTime.now()).toUtc().toIso8601String(),
};

Map<String, dynamic> notificationPageJson(
  List<Map<String, dynamic>> items, {
  String? nextCursor,
  int? unreadCount,
}) => {
  'items': items,
  'next_cursor': nextCursor,
  'unread_count':
      unreadCount ?? items.where((item) => item['read_at'] == null).length,
};
