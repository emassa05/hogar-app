import '../domain/task_entities.dart';
import 'task_state.dart';

abstract final class TaskStrings {
  static String? timeRange(String? time) {
    if (time == null) return null;
    return switch (int.tryParse(time.split(':').first) ?? -1) {
      >= 7 && < 13 => '7–13 h',
      >= 13 && < 20 => '13–20 h',
      >= 20 && < 23 => '20–23 h',
      _ => time,
    };
  }

  static const tasks = 'Tareas';
  static const all = 'Todas';
  static const mine = 'Mías';
  static const available = 'Disponibles';
  static const overdue = 'Atrasadas';
  static const overdueTag = 'Atrasada';
  static const upcomingTag = 'Próxima';
  static const unassignedTag = 'Sin responsable';
  static const completedTag = 'Completada';
  static const take = 'Tomar';
  static const minutesUnit = 'min';
  static const chooseCategoryBody =
      'Agrupa la tarea y le da color en el reparto y las estadísticas.';
  static const today = 'Hoy';
  static const routine = 'Rutina';
  static const todayLabel = 'Hoy';
  static const filters = 'Filtros';
  static const activeFilters = 'Filtros activos';
  static const clearFilters = 'Limpiar';
  static const showResults = 'Ver resultados';
  static const status = 'Estado';
  static const pendingFilter = 'Pendientes';
  static const overdueFilter = 'Atrasadas';
  static const completedFilter = 'Completadas';
  static const category = 'Categoría';
  static const anyCategory = 'Todas';
  static const period = 'Periodo';
  static const thisWeek = 'Esta semana';
  static const thisMonth = 'Este mes';
  static const resetFilters = 'Limpiar filtros';
  static const emptyTitle = 'No hay tareas aquí';
  static const emptyBody =
      'Prueba con otro día o cambia los filtros. También puedes crear una tarea nueva.';
  static const newTask = 'Nueva tarea';
  static const unplannedTitle = 'Registrar imprevisto';
  static const unplannedEntry = '¿Ya la hiciste? Regístrala como imprevisto';
  static const unplannedEntryBody = 'Cuenta en la carga real del hogar';
  static const unplannedNoticeTitle = 'Esto ya ocurrió';
  static const unplannedNoticeBody =
      'Registra una tarea que no estaba planificada para que cuente en la carga real del hogar. Se guarda como completada.';
  static const whatHappened = 'Qué pasó';
  static const whatHappenedHint = 'Por ejemplo, limpiar lo que tiró el perro';
  static const whenHappened = 'Cuándo fue';
  static const actualDuration = 'Duración real';
  static const registerDone = 'Registrar como hecha';
  static const similarTitle = '¿Ya estaba en la lista?';
  static const similarBody =
      'Hay tareas parecidas cerca de esa fecha. Si es otra distinta, regístrala igualmente.';
  static const registerAnyway = 'Registrar igualmente';
  static const nobodyAssigned = 'Sin responsable';
  static const closeTask = 'Cerrar tarea';
  static const discardTitle = '¿Descartar la tarea?';
  static const discard = 'Descartar';
  static const keepEditing = 'Seguir editando';
  static const margin = 'Con margen';
  static const overloaded = 'Sobrecargado';
  static const atCapacity = 'Al límite';
  static String weeklyLoad(double share, int? capacity) {
    final percent = share
        .toStringAsFixed(share == share.round() ? 0 : 1)
        .replaceAll('.', ',');
    return capacity == null ? '$percent %' : '$percent % de $capacity %';
  }

  static const createTask = 'Crear tarea';
  static const openTask = 'Abrir tarea';
  static const taskDetail = 'Detalle de tarea';
  static const moreActions = 'Más acciones';
  static const complete = 'Completar';
  static const completeTask = 'Completar tarea';
  static const completed = 'Completada';
  static const howLong = '¿Cuánto tardaste?';
  static const realTimeHelp =
      'Se registra el tiempo real para que el índice de carga refleje lo que costó de verdad.';
  static const register = 'Registrar';
  static const lessMinutes = 'Restar 5 minutos';
  static const moreMinutes = 'Sumar 5 minutos';
  static const takeTitle = '¿Seguro que quieres tomar esta tarea?';
  static const release = 'Liberar mi parte';
  static const releaseBody = 'Quedará libre para que otra persona la tome';
  static const reassign = 'Reasignar';
  static const reassignBody = 'Cambia quién se hace cargo';
  static const reassignTitle = 'Reasignar tarea';
  static const reassignHelp =
      'Elige quién se hace cargo. El cambio queda registrado en el historial de la tarea.';
  static const reassignPart = 'Qué parte';
  static const reassignWho = 'Quién la hace';
  static const reassignConfirm = 'Reasignar';
  static const leaveFree = 'Dejar libre';
  static const leaveFreeBody = 'Cualquier integrante podrá tomarla';
  static const alreadyParticipates = 'Ya participa en esta tarea';
  static const currentAssignee = 'Responsable actual';
  static String partOf(String name) => 'Parte de $name';
  static String freePart(int number) => 'Parte libre $number';
  static const editTask = 'Editar tarea';
  static const editTaskBody = 'Nombre, categoría, fecha y detalles';
  static const deleteTask = 'Eliminar tarea';
  static const deleteTaskBody = 'Se borra para todo el hogar';
  static const deleteConfirm = 'Eliminar la tarea';
  static const weight = 'Cómo pesa esta tarea';
  static const history = 'Historial';
  static const historyEmpty = 'Todavía no hay movimientos en esta tarea.';
  static const historyLoadMore = 'Ver movimientos anteriores';
  static const historyUnknownActor = 'Automático';
  static String people(int count) => '$count personas';
  static const freeSpot = 'Libre';
  static const saveChanges = 'Guardar cambios';
  static const name = 'Nombre';
  static const nameHelp = 'Frases cortas y accionables funcionan mejor.';
  static const nameHint = 'Limpiar el baño';
  static const description = 'Descripción o instrucciones';
  static const descriptionHint = 'Lo que conviene saber para hacerla bien';
  static const date = 'Fecha';
  static const time = 'Hora';
  static const noTime = 'Sin hora';
  static const chooseCategory = 'Elige una categoría';
  static const weightTitle = '¿Cuánto pesa esta tarea?';
  static const weightBody =
      'Estos cuatro valores alimentan el índice de carga doméstica.';
  static const durationLabel = 'Duración estimada';
  static const effort = 'Esfuerzo físico';
  static const effortHelp =
      'Cuánto cansa físicamente: agacharse, cargar peso, estar de pie.';
  static const mentalLoad = 'Carga mental';
  static const mentalLoadHelp =
      'Cuánto hay que planificar, recordar o decidir. Es trabajo aunque no se vea.';
  static const priority = 'Prioridad';
  static const whoTitle = '¿Quién la hace?';
  static const assigned = 'Asignada a una persona';
  static const assignedBody = 'Una responsable concreta';
  static const shared = 'Compartida';
  static const sharedBody = 'Varias personas a la vez';
  static const free = 'Disponible para tomar';
  static const freeBody = 'Sin responsable; la toma quien pueda';
  static const chooseAssignee = 'Elige a la responsable';
  static const choosePeople = 'Elige a quienes participan';
  static const onlyAdminsAssign =
      'Solo quien administra el hogar puede asignar tareas a otras personas.';
  static const back = 'Atrás';
  static const continueLabel = 'Continuar';
  static const lowScale = 'Muy bajo';
  static const highScale = 'Muy alto';
  static const lowMentalLoad = 'Nula';
  static const highMentalLoad = 'Muy alta';
  static const otherDuration = 'Otra';
  static const titleRequired = 'Escribe un nombre para la tarea.';
  static const categoryRequired = 'Elige una categoría.';
  static const chooseSomeone = 'Elige al menos a una persona.';
  static const unavailable = 'Este contenido ya no está disponible.';

  static String stepOf(int step) => 'Paso $step de 3';
  static String minutes(int value) => '$value min';
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours h' : '$hours h $rest';
  }

  static String estimated(int minutes) => 'Estimado: ${duration(minutes)}';
  static String takeBody(int minutes) =>
      'Pasará a tu nombre y sumará ${duration(minutes)} a tu carga de esta semana.';
  static String deleteTitle(String title) => '¿Eliminar «$title»?';
  static const deleteBody =
      'Se elimina para todo el hogar. El historial de cumplimiento se conserva.';
  static String eventLabel(TaskEventType type) => switch (type) {
    TaskEventType.created => 'Creó la tarea',
    TaskEventType.updated => 'Editó la tarea',
    TaskEventType.assigned => 'Cambió la asignación',
    TaskEventType.taken => 'Tomó la tarea',
    TaskEventType.released => 'Liberó la tarea',
    TaskEventType.completed => 'Completó la tarea',
    TaskEventType.swapped => 'Aceptó un intercambio',
    TaskEventType.handedOver => 'Recibió la tarea cedida',
    TaskEventType.deleted => 'Eliminó la tarea',
    TaskEventType.commentModerated => 'Ocultó un comentario',
    TaskEventType.unknown => 'Actualizó la tarea',
  };
  static String registeredMinutes(int minutes) =>
      '${duration(minutes)} registrados';
  static String scaleLabel(int value) => switch (value) {
    1 => 'Muy bajo',
    2 => 'Bajo',
    3 => 'Medio',
    4 => 'Alto',
    _ => 'Muy alto',
  };
  static String feminineScaleLabel(int value) => switch (value) {
    1 => 'Muy baja',
    2 => 'Baja',
    3 => 'Media',
    4 => 'Alta',
    _ => 'Muy alta',
  };
  static String priorityLabel(TaskPriority priority) => switch (priority) {
    TaskPriority.low => 'Baja',
    TaskPriority.medium => 'Media',
    TaskPriority.high => 'Alta',
  };
  static String weightSummary(HouseholdTask task) =>
      'esfuerzo ${scaleLabel(task.effort).toLowerCase()} · '
      'carga mental ${feminineScaleLabel(task.mentalLoad).toLowerCase()} · '
      'prioridad ${priorityLabel(task.priority).toLowerCase()}';
  static String periodLabel(TaskPeriod period) => switch (period) {
    TaskPeriod.day => today,
    TaskPeriod.week => thisWeek,
    TaskPeriod.month => thisMonth,
  };
  static String statusLabel(TaskStatus status) => switch (status) {
    TaskStatus.pending => pendingFilter,
    TaskStatus.overdue => overdueFilter,
    TaskStatus.completed => completedFilter,
  };

  static const _weekdayLetters = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  static const _weekdayShort = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];
  static const _weekdayLong = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];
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

  static String weekdayLetter(DateTime day) => _weekdayLetters[day.weekday - 1];
  static String weekdayLong(DateTime day) => _weekdayLong[day.weekday - 1];
  static String shortDate(DateTime day) =>
      '${_weekdayShort[day.weekday - 1]} ${day.day} ${_months[day.month - 1]}';
  static String relativeDay(DateTime day, DateTime today) {
    final difference = TaskDates.daysBetween(today, day);
    return switch (difference) {
      0 => 'Hoy',
      1 => 'Mañana',
      -1 => 'Ayer',
      _ => shortDate(day),
    };
  }

  static String moment(DateTime value, DateTime today) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${relativeDay(TaskDates.dateOnly(value), today)} $hour:$minute';
  }

  static String dueLabel(HouseholdTask task, DateTime today) {
    final day = relativeDay(task.dueDate, today);
    return task.dueTime == null ? day : '$day ${task.dueTime}';
  }
}

abstract final class TaskDates {
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
  static DateTime startOfWeek(DateTime value) =>
      DateTime(value.year, value.month, value.day - value.weekday + 1);
  static DateTime addDays(DateTime value, int days) =>
      DateTime(value.year, value.month, value.day + days);
}
