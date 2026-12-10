import '../domain/load_distribution.dart';

abstract final class LoadStrings {
  static String period(LoadPeriod period) => switch (period) {
    LoadPeriod.week => 'Semana',
    LoadPeriod.month => 'Mes',
  };
  static const previous = 'Periodo anterior';
  static const next = 'Periodo siguiente';
  static const distribution = 'Reparto frente a capacidad';
  static const actual = 'Real';
  static const agreedCapacity = 'Capacidad acordada';
  static const capacityMissing =
      'Aún no hay un reparto de capacidad acordado para este periodo.';
  static const byMember = 'Por integrante';
  static const inRange = 'En rango';
  static const loading = 'Cargando la carga del hogar…';
  static const balancedTitle = 'Reparto equilibrado';
  static String balancedBody(int threshold) =>
      'Nadie se desvía más de $threshold puntos de su capacidad esperada. '
      'No hay sugerencias pendientes.';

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

  static String range(LoadPeriod period, DateTime start, DateTime end) {
    if (period == LoadPeriod.month) {
      return '${_capitalized(_months[start.month - 1])} de ${start.year}';
    }
    final endLabel = '${end.day} de ${_months[end.month - 1]}';
    return start.month == end.month
        ? '${start.day} – $endLabel'
        : '${start.day} de ${_months[start.month - 1]} – $endLabel';
  }

  static String _capitalized(String value) =>
      value[0].toUpperCase() + value.substring(1);

  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final rest = minutes % 60;
    return rest == 0
        ? '${minutes ~/ 60} h'
        : '${minutes ~/ 60} h ${rest.toString().padLeft(2, '0')}';
  }

  static String tasks(int count) => count == 1 ? '1 tarea' : '$count tareas';
  static String percent(double value) => '${value.round()}%';
  static String ofCapacity(int capacity) => 'de $capacity%';
  static String deviation(double points) {
    final rounded = points.round();
    return rounded > 0 ? '+$rounded pts' : '−${rounded.abs()} pts';
  }
}
