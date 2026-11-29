// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get emptyTaskList => 'Keine Aufgaben zu erledigen';

  @override
  String get taskList => 'Aufgabenliste';

  @override
  String get addTask => 'Aufgabe hinzufügen';

  @override
  String get deleteTask => 'Aufgabe löschen';

  @override
  String get noDescription => 'Keine Beschreibung';

  @override
  String get newTask => 'Neue Aufgabe';

  @override
  String get newTaskSubtitle =>
      'Organisiere, was du als Nächstes erledigen möchtest.';

  @override
  String get taskTitleLabel => 'Titel der Aufgabe';

  @override
  String get taskTitleHint => 'Beispiel: Flutter lernen';

  @override
  String get taskTitleRequired => 'Gib einen Titel ein';

  @override
  String get taskDescriptionLabel => 'Beschreibung der Aufgabe';

  @override
  String get taskDescriptionHint => 'Schreibe die Details deiner Aufgabe';

  @override
  String get addDateTime => 'Datum und Uhrzeit hinzufügen';

  @override
  String get dateTimeSelected => 'Datum und Uhrzeit ausgewählt';

  @override
  String get startDateTime => 'Beginn';

  @override
  String get endDateTime => 'Ende';

  @override
  String get addStartDateTime => 'Startdatum und -uhrzeit hinzufügen';

  @override
  String get addEndDateTime => 'Enddatum und -uhrzeit hinzufügen';

  @override
  String get startDateTimeRequired => 'Wähle Startdatum und -uhrzeit aus';

  @override
  String get endDateTimeRequired => 'Wähle Enddatum und -uhrzeit aus';

  @override
  String get endBeforeStart => 'Das Ende muss nach dem Beginn liegen';

  @override
  String get saveTask => 'Aufgabe speichern';

  @override
  String get back => 'Zurück';

  @override
  String get changeLanguage => 'Sprache ändern';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Aufgabe $taskTitle als erledigt markieren';
  }
}
