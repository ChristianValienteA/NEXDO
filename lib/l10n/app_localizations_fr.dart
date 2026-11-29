// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get emptyTaskList => 'Aucune tâche à effectuer';

  @override
  String get taskList => 'Liste des tâches';

  @override
  String get addTask => 'Ajouter une tâche';

  @override
  String get deleteTask => 'Supprimer la tâche';

  @override
  String get noDescription => 'Aucune description';

  @override
  String get newTask => 'Nouvelle tâche';

  @override
  String get newTaskSubtitle =>
      'Organisez ce que vous souhaitez faire ensuite.';

  @override
  String get taskTitleLabel => 'Titre de la tâche';

  @override
  String get taskTitleHint => 'Exemple : Étudier Flutter';

  @override
  String get taskTitleRequired => 'Saisissez un titre';

  @override
  String get taskDescriptionLabel => 'Description de la tâche';

  @override
  String get taskDescriptionHint => 'Écrivez les détails de votre tâche';

  @override
  String get addDateTime => 'Ajouter une date et une heure';

  @override
  String get dateTimeSelected => 'Date et heure sélectionnées';

  @override
  String get startDateTime => 'Début';

  @override
  String get endDateTime => 'Fin';

  @override
  String get addStartDateTime => 'Ajouter la date et l\'heure de début';

  @override
  String get addEndDateTime => 'Ajouter la date et l\'heure de fin';

  @override
  String get startDateTimeRequired =>
      'Sélectionnez la date et l\'heure de début';

  @override
  String get endDateTimeRequired => 'Sélectionnez la date et l\'heure de fin';

  @override
  String get endBeforeStart => 'La fin doit être postérieure au début';

  @override
  String get saveTask => 'Enregistrer la tâche';

  @override
  String get back => 'Retour';

  @override
  String get changeLanguage => 'Changer de langue';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Marquer $taskTitle comme terminée';
  }
}
