// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get emptyTaskList => '没有待办任务';

  @override
  String get taskList => '任务列表';

  @override
  String get addTask => '添加任务';

  @override
  String get deleteTask => '删除任务';

  @override
  String get noDescription => '暂无描述';

  @override
  String get newTask => '新任务';

  @override
  String get newTaskSubtitle => '安排接下来要做的事情。';

  @override
  String get taskTitleLabel => '任务标题';

  @override
  String get taskTitleHint => '例如：学习 Flutter';

  @override
  String get taskTitleRequired => '请输入标题';

  @override
  String get taskDescriptionLabel => '任务描述';

  @override
  String get taskDescriptionHint => '写下任务的详细信息';

  @override
  String get addDateTime => '添加日期和时间';

  @override
  String get dateTimeSelected => '已选择日期和时间';

  @override
  String get startDateTime => '开始';

  @override
  String get endDateTime => '结束';

  @override
  String get addStartDateTime => '添加开始日期和时间';

  @override
  String get addEndDateTime => '添加结束日期和时间';

  @override
  String get startDateTimeRequired => '请选择开始日期和时间';

  @override
  String get endDateTimeRequired => '请选择结束日期和时间';

  @override
  String get endBeforeStart => '结束时间必须晚于开始时间';

  @override
  String get saveTask => '保存任务';

  @override
  String get back => '返回';

  @override
  String get changeLanguage => '切换语言';

  @override
  String markTaskCompleted(Object taskTitle) {
    return '将 $taskTitle 标记为已完成';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get emptyTaskList => '没有待办任务';

  @override
  String get addTask => '添加任务';

  @override
  String get deleteTask => '删除任务';

  @override
  String get noDescription => '暂无描述';

  @override
  String get newTask => '新任务';

  @override
  String get newTaskSubtitle => '安排接下来要做的事情。';

  @override
  String get taskTitleLabel => '任务标题';

  @override
  String get taskTitleHint => '例如：学习 Flutter';

  @override
  String get taskTitleRequired => '请输入标题';

  @override
  String get taskDescriptionLabel => '任务描述';

  @override
  String get taskDescriptionHint => '写下任务的详细信息';

  @override
  String get addDateTime => '添加日期和时间';

  @override
  String get dateTimeSelected => '已选择日期和时间';

  @override
  String get saveTask => '保存任务';

  @override
  String get back => '返回';

  @override
  String get changeLanguage => '切换语言';

  @override
  String markTaskCompleted(Object taskTitle) {
    return '将 $taskTitle 标记为已完成';
  }
}
