import '../domain/routine_entities.dart';

abstract final class RoutineStrings {
  static const makeRoutine = 'Convertir en rutina';
  static const makeRoutineBody = 'Se repite y se reparte entre integrantes';
  static const newRoutine = 'Nueva rutina';
  static const createRoutine = 'Crear rutina';
  static const frequency = 'Frecuencia';
  static const startsOn = 'Empieza';
  static const endsOn = 'Termina';
  static const noEnd = 'Sin fecha de término';
  static const removeEnd = 'Quitar fecha de término';
  static const daysUnit = 'días';
  static const fewerDays = 'Menos días';
  static const moreDays = 'Más días';
  static const distribution = 'Reparto entre integrantes';
  static const rotationOrder = 'Orden de rotación';
  static const chooseTwo = 'Elige a las dos personas que se turnan';
  static const chooseOne = 'Elige a la persona responsable';
  static const chooseDays = 'Elige al menos un día.';
  static const needTwo = 'Elige a dos personas.';
  static const needRotation = 'La rotación necesita al menos dos personas.';
  static const onlyAdminsRotate =
      'Solo quien administra el hogar puede repartir una rutina entre varias personas.';
  static const reorder =
      'Arrastra para cambiar el orden. Toca a alguien para sacarlo o volver a sumarlo.';
  static const excluded = 'Fuera de la rotación';
  static const endRoutine = 'Terminar rutina';
  static const endRoutineBody = 'Deja de repetirse desde hoy';
  static const endConfirm = 'Terminar la rutina';
  static const endSheetBody =
      'Se eliminan las próximas repeticiones pendientes. Las ya hechas se conservan en el historial.';
  static const weekdayLetters = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  static const weekdayNames = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static String endTitle(String title) => '¿Terminar «$title»?';
  static String monthlyHint(int day) =>
      'Se repite el día $day de cada mes, según la fecha de inicio.';

  static String frequencyLabel(RoutineFrequency frequency) =>
      switch (frequency) {
        RoutineFrequency.daily => 'Diaria',
        RoutineFrequency.weekly => 'Días concretos',
        RoutineFrequency.interval => 'Cada X días',
        RoutineFrequency.monthly => 'Mensual',
      };

  static String distributionLabel(RoutineDistribution value) => switch (value) {
    RoutineDistribution.rotating => 'Rotativa',
    RoutineDistribution.alternating => 'Alternada',
    RoutineDistribution.fixed => 'Fija',
    RoutineDistribution.free => 'Disponible para tomar',
  };

  static String distributionBody(RoutineDistribution value) => switch (value) {
    RoutineDistribution.rotating =>
      'Cada repetición pasa a la siguiente persona del orden.',
    RoutineDistribution.alternating => 'Se van turnando dos integrantes fijos.',
    RoutineDistribution.fixed => 'Siempre la misma persona.',
    RoutineDistribution.free =>
      'Sin responsable; la toma quien pueda cada vez.',
  };
}
