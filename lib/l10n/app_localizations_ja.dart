// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get emptyTaskList => 'やるべきタスクはありません';

  @override
  String get taskList => 'タスク一覧';

  @override
  String get addTask => 'タスクを追加';

  @override
  String get deleteTask => 'タスクを削除';

  @override
  String get noDescription => '説明なし';

  @override
  String get newTask => '新しいタスク';

  @override
  String get newTaskSubtitle => '次にやりたいことを整理しましょう。';

  @override
  String get taskTitleLabel => 'タスクのタイトル';

  @override
  String get taskTitleHint => '例：Flutter を学ぶ';

  @override
  String get taskTitleRequired => 'タイトルを入力してください';

  @override
  String get taskDescriptionLabel => 'タスクの説明';

  @override
  String get taskDescriptionHint => 'タスクの詳細を入力してください';

  @override
  String get addDateTime => '日時を追加';

  @override
  String get dateTimeSelected => '日時を選択しました';

  @override
  String get startDateTime => '開始';

  @override
  String get endDateTime => '終了';

  @override
  String get addStartDateTime => '開始日時を追加';

  @override
  String get addEndDateTime => '終了日時を追加';

  @override
  String get startDateTimeRequired => '開始日時を選択してください';

  @override
  String get endDateTimeRequired => '終了日時を選択してください';

  @override
  String get endBeforeStart => '終了は開始より後にしてください';

  @override
  String get saveTask => 'タスクを保存';

  @override
  String get back => '戻る';

  @override
  String get changeLanguage => '言語を変更';

  @override
  String markTaskCompleted(Object taskTitle) {
    return '$taskTitle を完了としてマーク';
  }
}
