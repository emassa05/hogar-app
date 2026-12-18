abstract final class DashboardStrings {
  static String greeting(String name) {
    final first = name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? 'Hola' : 'Hola, $first';
  }

  static const takeTask = 'Tomar tarea';
  static const unavailable = 'Esta tarea ya no está disponible.';
  static const myWeek = 'Tu parte de la semana';
  static const seeDetail = 'Ver detalle';
  static const plannedThisWeek = 'planificadas\nesta semana';
  static String agreed(int percent) => 'Acordado $percent %';
  static String progress(String done, int completed, int planned) =>
      '$done hechas · $completed de $planned tareas';
  static const overdue = 'Atrasada';
  static const current = 'Tarea actual';
  static const now = 'Ahora';
  static const today = 'Tareas de hoy';
  static const available = 'Disponibles para tomar';
  static const loading = 'Cargando el panel del hogar…';
  static const clearTitle = 'Hoy no hay nada pendiente';
  static const clearBody =
      'El hogar está al día y el reparto de la semana se mantiene dentro de lo acordado.';
  static const useTemplate = 'Usar una plantilla';
  static const unassigned = 'Sin responsable';
  static const routine = 'Rutina';
  static const shared = 'Compartida';
  static const single = 'Puntual';
  static const unplanned = 'Imprevisto';
  static const todayLabel = 'Hoy';
  static const yesterdayLabel = 'Ayer';
  static const tomorrowLabel = 'Mañana';
  static const _months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0
        ? '$hours h'
        : '$hours h ${rest.toString().padLeft(2, '0')}';
  }

  static String due(DateTime date, String? time, DateTime today) {
    final day = DateTime(date.year, date.month, date.day);
    final label = switch (day.difference(today).inDays) {
      0 => todayLabel,
      -1 => yesterdayLabel,
      1 => tomorrowLabel,
      _ => '${date.day} ${_months[date.month - 1]}',
    };
    return time == null ? label : '$label $time';
  }
}
