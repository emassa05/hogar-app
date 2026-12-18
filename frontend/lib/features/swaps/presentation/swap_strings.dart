abstract final class SwapStrings {
  static String points(double value) {
    final amount = value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '')
        .replaceAll('.', ',');
    return '$amount puntos';
  }

  static String impact(String first, String second) =>
      'Esta semana · $first · $second';
  static String change(String name, double before, double after) =>
      '$name ${before.round()} % → ${after.round()} %';
  static const propose = 'Proponer intercambio';
  static const proposeBody = 'Cambia esta tarea por una de otra persona';
  static const youGive = 'Tú entregas';
  static String gives(String name) => '$name entrega';
  static const otherGives = 'A cambio recibes';
  static const chooseTask = 'Elige una tarea a cambio';
  static String chooseHint(int count) => count == 1
      ? 'Toca para ver 1 tarea de otras personas'
      : 'Toca para ver $count tareas de otras personas';
  static const noCandidates = 'Nadie más tiene tareas pendientes para cambiar.';
  static const chooseTitle = 'Elige la tarea que recibes';
  static const balanceNote =
      'La reasignación solo se aplica cuando la otra persona acepta. Mientras tanto, cada tarea sigue con su responsable actual.';
  static const message = 'Mensaje (opcional)';
  static const messageHint = 'Por ejemplo, el sábado tengo médico';
  static const send = 'Enviar propuesta';
  static const checking = 'Buscando tareas pendientes…';
  static const unavailable =
      'No se pudieron consultar las tareas. Vuelve a abrir el menú.';
  static const title = 'Intercambio';
  static const anyone = 'Cualquier integrante';
  static String waitingFor(String name) => 'Esperando a $name';
  static String proposedBy(String name) => '$name te propone un intercambio';
  static const accepted = 'Intercambio aplicado';
  static const declined = 'Propuesta rechazada';
  static const cancelled = 'Propuesta cancelada';
  static String sentAgo(DateTime sentAt, DateTime now) {
    final minutes = now.difference(sentAt).inMinutes;
    if (minutes < 1) return 'Enviada hace un momento';
    if (minutes < 60) return 'Enviada hace $minutes min';
    final hours = minutes ~/ 60;
    if (hours < 24) return 'Enviada hace $hours h';
    final days = hours ~/ 24;
    return days == 1 ? 'Enviada hace 1 día' : 'Enviada hace $days días';
  }

  static const stepSent = 'Enviada';
  static String stepAnswer(String name) => 'Responde $name';
  static const stepApplied = 'Se aplica';
  static const pendingBody =
      'La reasignación solo se aplica cuando las dos personas confirman. Mientras tanto, cada tarea sigue con su responsable actual.';
  static const theSwap = 'El intercambio';
  static const theMessage = 'Mensaje';
  static const cancel = 'Cancelar la propuesta';
  static const accept = 'Aceptar intercambio';
  static const decline = 'Rechazar';
  static const view = 'Ver propuesta';
  static String incoming(int count) => count == 1
      ? 'Tienes 1 propuesta de intercambio'
      : 'Tienes $count propuestas de intercambio';
}
