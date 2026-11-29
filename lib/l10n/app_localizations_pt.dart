// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get emptyTaskList => 'Não há tarefas para fazer';

  @override
  String get taskList => 'Lista de tarefas';

  @override
  String get addTask => 'Adicionar tarefa';

  @override
  String get deleteTask => 'Excluir tarefa';

  @override
  String get noDescription => 'Sem descrição';

  @override
  String get newTask => 'Nova tarefa';

  @override
  String get newTaskSubtitle => 'Organize o que deseja fazer em seguida.';

  @override
  String get taskTitleLabel => 'Título da tarefa';

  @override
  String get taskTitleHint => 'Exemplo: Estudar Flutter';

  @override
  String get taskTitleRequired => 'Digite um título';

  @override
  String get taskDescriptionLabel => 'Descrição da tarefa';

  @override
  String get taskDescriptionHint => 'Escreva os detalhes da sua tarefa';

  @override
  String get addDateTime => 'Adicionar data e hora';

  @override
  String get dateTimeSelected => 'Data e hora selecionadas';

  @override
  String get startDateTime => 'Início';

  @override
  String get endDateTime => 'Conclusão';

  @override
  String get addStartDateTime => 'Adicionar data e hora de início';

  @override
  String get addEndDateTime => 'Adicionar data e hora de conclusão';

  @override
  String get startDateTimeRequired => 'Selecione a data e hora de início';

  @override
  String get endDateTimeRequired => 'Selecione a data e hora de conclusão';

  @override
  String get endBeforeStart => 'A conclusão deve ser posterior ao início';

  @override
  String get saveTask => 'Salvar tarefa';

  @override
  String get back => 'Voltar';

  @override
  String get changeLanguage => 'Alterar idioma';

  @override
  String markTaskCompleted(Object taskTitle) {
    return 'Marcar $taskTitle como concluída';
  }
}
