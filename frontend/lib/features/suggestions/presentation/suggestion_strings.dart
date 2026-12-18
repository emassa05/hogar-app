import '../../templates/domain/template_entities.dart';
import '../domain/suggestion_entities.dart';

abstract final class SuggestionStrings {
  static const title = 'Sugerencias';
  static const previous = 'Sugerencias anteriores';
  static const outcomes = {
    SuggestionStatus.approved: 'Aprobada',
    SuggestionStatus.rejected: 'Rechazada',
    SuggestionStatus.dismissed: 'Descartada',
    SuggestionStatus.obsolete: 'Ya no aplica',
  };
  static String proposed(int count) =>
      count == 1 ? '1 cambio propuesto' : '$count cambios propuestos';
  static String detected(String summary) => 'Detectado: $summary';
  static const oneByOne = 'Una a una';
  static const why = 'Por qué';
  static const accept = 'Aceptar';
  static const decline = 'Rechazar';
  static const approve = 'Aprobar';
  static const dismiss = 'Descartar';
  static const open = 'Ver sugerencia';
  static const footer =
      'Las sugerencias solo usan disponibilidad, restricciones, preferencias, '
      'historial y carga acumulada. Nunca se aplican solas: siempre hay una '
      'confirmación.';
  static String toBalance(int count) => count == 1
      ? '1 sugerencia para equilibrar'
      : '$count sugerencias para equilibrar';
  static String position(int index, int total) => 'Sugerencia $index de $total';
  static const suggested = 'Redistribución sugerida';
  static const factors = 'Factores considerados';
  static const agreements = 'Acuerdos';
  static const gone = 'Esta sugerencia ya no está disponible.';
  static const balancedTitle = 'El reparto está equilibrado';
  static String balancedBody(int? threshold) => threshold == null
      ? 'Nadie se desvía de su capacidad esperada, así que no hay nada que proponer.'
      : 'Nadie se desvía más de $threshold puntos de su capacidad esperada, '
            'así que no hay nada que proponer.';
  static const noProposalsTitle = 'Por ahora no hay cambios que proponer';
  static const stillImbalanced =
      'El reparto sigue desequilibrado. Te avisaremos cuando haya una nueva sugerencia.';
  static String currentImbalance(int points) =>
      'Desequilibrio actual: $points ${points == 1 ? 'punto' : 'puntos'}';
  static const inactiveTitle = 'Aún no hay sugerencias';
  static const capacityMissing =
      'Las sugerencias aparecen cuando el hogar acuerda un reparto de capacidad.';
  static const thresholdMissing =
      'Las sugerencias aparecen cuando el hogar define un umbral de desequilibrio.';
  static const awaitingApproval = 'Esperando la aprobación de un administrador';

  static String awaiting(List<UserReference> members) =>
      'Esperando a ${_names(members)}';

  static String headline(Suggestion suggestion) {
    final changes = suggestion.changes;
    if (changes.length == 1) {
      return 'Pasar «${changes.single.title}» a '
          '${firstName(changes.single.to.displayName)}';
    }
    return 'Reasignar ${changes.length} tareas';
  }

  static String change(SuggestionChange change) =>
      '${firstName(change.from.displayName)} → '
      '${firstName(change.to.displayName)} · ${date(change.dueDate)}';

  static String footnote(Suggestion suggestion) {
    final receivers = {
      for (final change in suggestion.changes) firstName(change.to.displayName),
    }.toList();
    final givers = {
      for (final change in suggestion.changes)
        firstName(change.from.displayName),
    }.toList();
    return 'Al aceptarla, ${_join(receivers)} '
        '${receivers.length == 1 ? 'recibirá' : 'recibirán'} la tarea cuando un '
        'administrador la apruebe. Hasta entonces sigue siendo de '
        '${_join(givers)}.';
  }

  static String factorLabel(String code) => switch (code) {
    'over_capacity' => 'Sobre su capacidad',
    'under_capacity' => 'Bajo su capacidad',
    'availability_match' => 'Disponibilidad',
    'preference_match' => 'Preferencias',
    'recent_history' => 'Historial',
    'accumulated_load' => 'Carga acumulada',
    _ => 'Otro factor',
  };

  static String decision(AgreementDecision decision) => switch (decision) {
    AgreementDecision.pending => 'Pendiente',
    AgreementDecision.accepted => 'Aceptó',
    AgreementDecision.declined => 'Rechazó',
  };

  static const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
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

  static String date(DateTime value) =>
      '${_weekdays[value.weekday - 1]} ${value.day} ${_months[value.month - 1]}';

  static String firstName(String name) {
    final first = name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? name : first;
  }

  static String _names(List<UserReference> members) =>
      _join([for (final member in members) firstName(member.displayName)]);

  static String _join(List<String> names) => names.length <= 1
      ? names.join()
      : '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';
}
