// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get emptyTaskList => 'No tasks to do';

  @override
  String get taskList => 'Task list';

  @override
  String get addTask => 'Add task';

  @override
  String get deleteTask => 'Delete task';

  @override
  String get noDescription => 'No description';

  @override
  String get newTask => 'New task';

  @override
  String get newTaskSubtitle => 'Organize what you want to do next.';

  @override
  String get taskTitleLabel => 'Task title';

  @override
  String get taskTitleHint => 'Example: Study Flutter';

  @override
  String get taskTitleRequired => 'Enter a title';

  @override
  String get taskDescriptionLabel => 'Task description';

  @override
  String get taskDescriptionHint => 'Write the details of your task';

  @override
  String get addDateTime => 'Add date and time';

  @override
  String get dateTimeSelected => 'Date and time selected';

  @override
  String get startDateTime => 'Start';

  @override
  String get endDateTime => 'End';

  @override
  String get addStartDateTime => 'Add start date and time';

  @override
  String get addEndDateTime => 'Add end date and time';

  @override
  String get startDateTimeRequired => 'Select a start date and time';

  @override
  String get endDateTimeRequired => 'Select an end date and time';

  @override
  String get endBeforeStart => 'The end must be after the start';

  @override
  String get saveTask => 'Save task';

  @override
  String get back => 'Back';

  @override
  String get changeLanguage => 'Change language';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Mark $taskTitle as completed';
  }
}
