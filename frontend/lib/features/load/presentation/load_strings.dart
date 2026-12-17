import '../domain/household_event.dart';
import '../domain/load_breakdown.dart';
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
  static const seeHistory = 'Ver historial';
  static const history = 'Historial';
  static String distributionBy(LoadPeriod period) => switch (period) {
    LoadPeriod.week => 'Reparto por semana',
    LoadPeriod.month => 'Reparto por mes',
  };
  static String latest(LoadPeriod period, int count) => switch (period) {
    LoadPeriod.week => 'últimas $count',
    LoadPeriod.month => 'últimos $count',
  };
  static String inNumbers(LoadPeriod period) => switch (period) {
    LoadPeriod.week => 'Esta semana en números',
    LoadPeriod.month => 'Este mes en números',
  };
  static const completedCount = 'Realizadas';
  static const overdueCount = 'Atrasadas';
  static const reassignedCount = 'Reasignadas';
  static const unplannedCount = 'Imprevistas';
  static const evolution = 'Evolución del desequilibrio';
  static const noHistory = 'Aún no hay historial para este periodo.';
  static String threshold(int points) =>
      'Umbral aceptable acordado por el hogar: $points puntos.';
  static String aboveThreshold(LoadPeriod period, int count) {
    final unit = switch (period) {
      LoadPeriod.week => count == 1 ? 'semana' : 'semanas',
      LoadPeriod.month => count == 1 ? 'mes' : 'meses',
    };
    return count == 1
        ? 'Lleva 1 $unit por encima.'
        : 'Llevan $count $unit por encima.';
  }

  static String pointLabel(LoadPeriod period, DateTime start, bool current) =>
      switch (period) {
        LoadPeriod.week => current ? 'esta' : '${isoWeek(start)}',
        LoadPeriod.month =>
          current ? 'este' : _months[start.month - 1].substring(0, 3),
      };

  static int isoWeek(DateTime date) {
    final thursday = DateTime(
      date.year,
      date.month,
      date.day + 4 - date.weekday,
    );
    final days = (thursday.difference(DateTime(thursday.year)).inHours / 24)
        .round();
    return 1 + days ~/ 7;
  }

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

  static const howItWorks = 'Cómo se calcula';
  static const formulaTooltip = 'Qué es el índice de carga';
  static const formula = 'minutos × (esfuerzo + carga mental) ÷ 2';
  static const formulaTitle = 'Índice de carga';
  static const formulaBody =
      'Cada tarea suma sus minutos multiplicados por el promedio entre su esfuerzo físico y su carga mental, de 1 a 5. '
      'Si la tarea es compartida, ese valor se reparte entre quienes participan.';
  static const formulaPriority =
      'La prioridad ordena el trabajo, pero no cambia el índice.';
  static const formulaFrequency =
      'Las tareas que se repiten suman una vez por cada vez que tocan en el periodo.';
  static const ofHousehold = 'del hogar';
  static const factorsCount = '4 factores';
  static const durationFactor = 'Duración';
  static const effortFactor = 'Esfuerzo físico';
  static const mentalFactor = 'Carga mental';
  static const frequencyFactor = 'Frecuencia';
  static const below = 'Por debajo';
  static const above = 'Por encima';
  static const heaviest = 'Qué pesa más';
  static const noPlannedTasks = 'No tiene tareas planificadas en este periodo.';
  static const noCapacityModel =
      'El hogar aún no acordó un reparto de capacidad. El índice se calcula igual, pero no se puede comparar con lo esperado.';
  static String indexOf(String name, String range) =>
      'Índice de $name · $range';
  static String inRangeOf(int threshold) => 'En rango ±$threshold';
  static String ofTotal(String member, String household) =>
      '$member de $household';
  static String average(double value) =>
      'media ${value.toStringAsFixed(1).replaceAll('.', ',')} de 5';
  static String occurrences(int member, int household) =>
      '$member de $household ocurrencias';
  static String points(double value) => '${value.round()} pts';
  static String shareSummary(
    String name,
    double share,
    int capacity,
    double deviation,
    bool imbalanced,
  ) {
    final base =
        '$name lleva ${share.round()} % de la carga con $capacity % de capacidad esperada';
    final points = deviation.abs().round();
    if (!imbalanced) return '$base: está dentro del rango acordado.';
    return deviation > 0
        ? '$base: $points puntos por encima.'
        : '$base: $points puntos por debajo.';
  }

  static String shareOnly(String name, double share) =>
      '$name lleva ${share.round()} % de la carga del hogar en este periodo.';
  static String topFactor(String factor, double percent) =>
      'Su mayor aporte está en ${factor.toLowerCase()}: ${percent.round()} % del total del hogar.';
  static String itemDetail(LoadBreakdownItem item) {
    final day = '${_weekdays[item.date.weekday - 1]} ${item.date.day}';
    final factor = item.mentalLoad >= 4 && item.mentalLoad >= item.effort
        ? 'carga mental ${item.mentalLoad}'
        : item.effort >= 4
        ? 'esfuerzo ${item.effort}'
        : duration(item.durationMinutes.round());
    return '$day · $factor';
  }

  static const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];

  static String tasks(int count) => count == 1 ? '1 tarea' : '$count tareas';
  static String percent(double value) => '${value.round()}%';
  static String ofCapacity(int capacity) => 'de $capacity%';
  static String deviation(double points) {
    final rounded = points.round();
    return rounded > 0 ? '+$rounded pts' : '−${rounded.abs()} pts';
  }

  static const activity = 'Actividad';
  static const allMembers = 'Todos';
  static const allKinds = 'Todo';
  static String kind(ActivityKind kind) => switch (kind) {
    ActivityKind.completions => 'Realizadas',
    ActivityKind.assignments => 'Asignaciones',
    ActivityKind.changes => 'Cambios',
  };
  static String eventType(HouseholdEventType type) => switch (type) {
    HouseholdEventType.created => 'Tarea creada',
    HouseholdEventType.updated => 'Tarea editada',
    HouseholdEventType.assigned => 'Tarea asignada',
    HouseholdEventType.taken => 'Tarea tomada',
    HouseholdEventType.released => 'Tarea liberada',
    HouseholdEventType.completed => 'Tarea realizada',
    HouseholdEventType.swapped => 'Tarea intercambiada',
    HouseholdEventType.handedOver => 'Tarea cedida',
    HouseholdEventType.deleted => 'Tarea eliminada',
    HouseholdEventType.commentModerated => 'Comentario moderado',
    HouseholdEventType.unknown => 'Cambio en la tarea',
  };
  static const automatic = 'Automático';
  static const noActivity = 'No hay actividad en este periodo.';
  static const noActivityFiltered = 'No hay actividad con estos filtros.';
  static const olderActivity = 'Ver actividad anterior';
  static String moment(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.day} ${_months[local.month - 1].substring(0, 3)} · '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
