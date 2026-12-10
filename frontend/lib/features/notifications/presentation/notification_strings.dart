abstract final class NotificationStrings {
  static const title = 'Avisos';
  static const open = 'Abrir avisos';
  static const more = 'Más opciones';
  static const markAllRead = 'Marcar todo como leído';
  static const all = 'Todos';
  static const tasks = 'Tareas';
  static const distribution = 'Reparto';
  static const today = 'Hoy';
  static const yesterday = 'Ayer';
  static const empty = 'No tienes avisos por ahora.';
  static const emptyFiltered = 'No hay avisos en esta categoría.';
  static const loadMore = 'Ver avisos anteriores';
  static const unread = 'Sin leer';
  static const _months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  static String day(DateTime date) =>
      '${date.day} de ${_months[date.month - 1]}';
  static String bell(int unread) => unread == 0
      ? open
      : unread == 1
      ? '$open, 1 sin leer'
      : '$open, $unread sin leer';
}
