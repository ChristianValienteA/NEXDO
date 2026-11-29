// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get emptyTaskList => 'Non ci sono attività da svolgere';

  @override
  String get taskList => 'Elenco attività';

  @override
  String get addTask => 'Aggiungi attività';

  @override
  String get deleteTask => 'Elimina attività';

  @override
  String get noDescription => 'Nessuna descrizione';

  @override
  String get newTask => 'Nuova attività';

  @override
  String get newTaskSubtitle => 'Organizza ciò che vuoi fare dopo.';

  @override
  String get taskTitleLabel => 'Titolo dell\'attività';

  @override
  String get taskTitleHint => 'Esempio: Studiare Flutter';

  @override
  String get taskTitleRequired => 'Inserisci un titolo';

  @override
  String get taskDescriptionLabel => 'Descrizione dell\'attività';

  @override
  String get taskDescriptionHint => 'Scrivi i dettagli della tua attività';

  @override
  String get addDateTime => 'Aggiungi data e ora';

  @override
  String get dateTimeSelected => 'Data e ora selezionate';

  @override
  String get startDateTime => 'Inizio';

  @override
  String get endDateTime => 'Fine';

  @override
  String get addStartDateTime => 'Aggiungi data e ora di inizio';

  @override
  String get addEndDateTime => 'Aggiungi data e ora di fine';

  @override
  String get startDateTimeRequired => 'Seleziona data e ora di inizio';

  @override
  String get endDateTimeRequired => 'Seleziona data e ora di fine';

  @override
  String get endBeforeStart => 'La fine deve essere successiva all\'inizio';

  @override
  String get saveTask => 'Salva attività';

  @override
  String get back => 'Indietro';

  @override
  String get changeLanguage => 'Cambia lingua';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Contrassegna $taskTitle come completata';
  }
}
