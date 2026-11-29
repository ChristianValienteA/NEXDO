// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get emptyTaskList => '할 일이 없습니다';

  @override
  String get taskList => '작업 목록';

  @override
  String get addTask => '작업 추가';

  @override
  String get deleteTask => '작업 삭제';

  @override
  String get noDescription => '설명 없음';

  @override
  String get newTask => '새 작업';

  @override
  String get newTaskSubtitle => '다음에 할 일을 정리하세요.';

  @override
  String get taskTitleLabel => '작업 제목';

  @override
  String get taskTitleHint => '예: Flutter 공부하기';

  @override
  String get taskTitleRequired => '제목을 입력하세요';

  @override
  String get taskDescriptionLabel => '작업 설명';

  @override
  String get taskDescriptionHint => '작업의 세부 정보를 입력하세요';

  @override
  String get addDateTime => '날짜 및 시간 추가';

  @override
  String get dateTimeSelected => '날짜와 시간이 선택되었습니다';

  @override
  String get startDateTime => '시작';

  @override
  String get endDateTime => '종료';

  @override
  String get addStartDateTime => '시작 날짜 및 시간 추가';

  @override
  String get addEndDateTime => '종료 날짜 및 시간 추가';

  @override
  String get startDateTimeRequired => '시작 날짜와 시간을 선택하세요';

  @override
  String get endDateTimeRequired => '종료 날짜와 시간을 선택하세요';

  @override
  String get endBeforeStart => '종료 시간은 시작 시간보다 늦어야 합니다';

  @override
  String get saveTask => '작업 저장';

  @override
  String get back => '뒤로';

  @override
  String get changeLanguage => '언어 변경';

  @override
  String markTaskCompleted(Object taskTitle) {
    return '$taskTitle 완료로 표시';
  }
}
