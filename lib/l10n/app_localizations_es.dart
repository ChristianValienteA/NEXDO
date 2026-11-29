// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get emptyTaskList => 'No hay tareas por hacer';

  @override
  String get taskList => 'Lista de tareas';

  @override
  String get addTask => 'Agregar tarea';

  @override
  String get deleteTask => 'Eliminar tarea';

  @override
  String get noDescription => 'Sin descripción';

  @override
  String get newTask => 'Nueva tarea';

  @override
  String get newTaskSubtitle => 'Organiza lo que quieres hacer después.';

  @override
  String get taskTitleLabel => 'Título de la tarea';

  @override
  String get taskTitleHint => 'Ejemplo: Estudiar Flutter';

  @override
  String get taskTitleRequired => 'Ingresa un título';

  @override
  String get taskDescriptionLabel => 'Descripción de la tarea';

  @override
  String get taskDescriptionHint => 'Escribe los detalles de tu tarea';

  @override
  String get addDateTime => 'Agregar fecha y hora';

  @override
  String get dateTimeSelected => 'Fecha y hora seleccionadas';

  @override
  String get startDateTime => 'Inicio';

  @override
  String get endDateTime => 'Fin';

  @override
  String get addStartDateTime => 'Agregar fecha y hora de inicio';

  @override
  String get addEndDateTime => 'Agregar fecha y hora de finalización';

  @override
  String get startDateTimeRequired => 'Selecciona la fecha y hora de inicio';

  @override
  String get endDateTimeRequired =>
      'Selecciona la fecha y hora de finalización';

  @override
  String get endBeforeStart => 'La finalización debe ser posterior al inicio';

  @override
  String get saveTask => 'Guardar tarea';

  @override
  String get back => 'Volver';

  @override
  String get changeLanguage => 'Cambiar idioma';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Marcar $taskTitle como completada';
  }
}
