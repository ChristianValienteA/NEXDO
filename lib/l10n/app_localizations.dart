import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// No description provided for @emptyTaskList.
  ///
  /// In es, this message translates to:
  /// **'No hay tareas por hacer'**
  String get emptyTaskList;

  /// No description provided for @taskList.
  ///
  /// In es, this message translates to:
  /// **'Lista de tareas'**
  String get taskList;

  /// No description provided for @addTask.
  ///
  /// In es, this message translates to:
  /// **'Agregar tarea'**
  String get addTask;

  /// No description provided for @deleteTask.
  ///
  /// In es, this message translates to:
  /// **'Eliminar tarea'**
  String get deleteTask;

  /// No description provided for @noDescription.
  ///
  /// In es, this message translates to:
  /// **'Sin descripción'**
  String get noDescription;

  /// No description provided for @newTask.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get newTask;

  /// No description provided for @newTaskSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza lo que quieres hacer después.'**
  String get newTaskSubtitle;

  /// No description provided for @taskTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título de la tarea'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleHint.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo: Estudiar Flutter'**
  String get taskTitleHint;

  /// No description provided for @taskTitleRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un título'**
  String get taskTitleRequired;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción de la tarea'**
  String get taskDescriptionLabel;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe los detalles de tu tarea'**
  String get taskDescriptionHint;

  /// No description provided for @addDateTime.
  ///
  /// In es, this message translates to:
  /// **'Agregar fecha y hora'**
  String get addDateTime;

  /// No description provided for @dateTimeSelected.
  ///
  /// In es, this message translates to:
  /// **'Fecha y hora seleccionadas'**
  String get dateTimeSelected;

  /// No description provided for @startDateTime.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get startDateTime;

  /// No description provided for @endDateTime.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get endDateTime;

  /// No description provided for @addStartDateTime.
  ///
  /// In es, this message translates to:
  /// **'Agregar fecha y hora de inicio'**
  String get addStartDateTime;

  /// No description provided for @addEndDateTime.
  ///
  /// In es, this message translates to:
  /// **'Agregar fecha y hora de finalización'**
  String get addEndDateTime;

  /// No description provided for @startDateTimeRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la fecha y hora de inicio'**
  String get startDateTimeRequired;

  /// No description provided for @endDateTimeRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la fecha y hora de finalización'**
  String get endDateTimeRequired;

  /// No description provided for @endBeforeStart.
  ///
  /// In es, this message translates to:
  /// **'La finalización debe ser posterior al inicio'**
  String get endBeforeStart;

  /// No description provided for @saveTask.
  ///
  /// In es, this message translates to:
  /// **'Guardar tarea'**
  String get saveTask;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @changeLanguage.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get changeLanguage;

  /// No description provided for @markTaskCompleted.
  ///
  /// In es, this message translates to:
  /// **'Marcar {taskTitle} como completada'**
  String markTaskCompleted(Object taskTitle);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
