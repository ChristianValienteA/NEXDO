import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexdo/add_task_screen.dart';
import 'package:nexdo/auth_screen.dart';
import 'package:nexdo/firebase_options.dart';
import 'package:nexdo/l10n/app_localizations.dart';
import 'package:nexdo/reminder_service.dart';
import 'package:nexdo/task.dart';
import 'package:nexdo/task_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const NexdoApp());
}

class NexdoApp extends StatefulWidget {
  const NexdoApp({super.key});

  @override
  State<NexdoApp> createState() => _NexdoAppState();
}

class _NexdoAppState extends State<NexdoApp> {
  Locale _selectedLocale = const Locale('es', 'CO');

  void _changeLocale(Locale locale) {
    setState(() {
      _selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXDO',
      locale: _selectedLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B8B68),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: _AuthGate(
        selectedLocale: _selectedLocale,
        onLocaleChanged: _changeLocale,
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({
    required this.selectedLocale,
    required this.onLocaleChanged,
  });

  final Locale selectedLocale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF17212B),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF63D6AD)),
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return const AuthScreen();

        return InicioPage(
          userId: user.uid,
          user: user,
          selectedLocale: selectedLocale,
          onLocaleChanged: onLocaleChanged,
        );
      },
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({
    super.key,
    required this.userId,
    required this.user,
    required this.selectedLocale,
    required this.onLocaleChanged,
  });

  final String userId;
  final User user;
  final Locale selectedLocale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  final TaskRepository _taskRepository = TaskRepository();
  List<Task> _tasks = <Task>[];
  bool _isLoading = true;
  StreamSubscription<List<Task>>? _tasksSubscription;

  @override
  void initState() {
    super.initState();
    _startTaskSync();
  }

  Future<void> _startTaskSync() async {
    try {
      await _taskRepository.migrateLocalTasksIfNeeded(widget.userId);
      _tasksSubscription = _taskRepository
          .watchTasks(widget.userId)
          .listen(
            (tasks) {
              if (!mounted) return;
              setState(() {
                _tasks = tasks;
                _isLoading = false;
              });
              unawaited(ReminderService.syncTaskReminders(tasks));
            },
            onError: (Object _) {
              if (!mounted) return;
              setState(() => _isLoading = false);
              _showError(
                'No fue posible cargar las tareas. Revisa las reglas de Firestore.',
              );
            },
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('No fue posible conectar con Firebase.');
    }
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }

  Future<void> _addTask() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (!mounted || newTask == null) return;

    await _saveTask(newTask);
  }

  Future<void> _editTask(int index) async {
    final editedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(task: _tasks[index]),
      ),
    );

    if (!mounted || editedTask == null) return;

    await _saveTask(editedTask);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF0FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWideScreen = constraints.maxWidth >= 740;
            final horizontalPadding = isWideScreen ? 0.0 : 18.0;
            final verticalPadding = isWideScreen ? 0.0 : 16.0;
            final panelWidth = isWideScreen
                ? constraints.maxWidth - (horizontalPadding * 2)
                : math.min(
                    480.0,
                    constraints.maxWidth - (horizontalPadding * 2),
                  );
            final panelHeight = math.max(
              0.0,
              constraints.maxHeight - (verticalPadding * 2),
            );

            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: SizedBox(
                  width: panelWidth,
                  height: panelHeight,
                  child: _TaskPanel(
                    isLoading: _isLoading,
                    tasks: _tasks,
                    user: widget.user,
                    onAddTask: _addTask,
                    onEditTask: _editTask,
                    onDeleteTask: _deleteTask,
                    onToggleTask: _toggleTask,
                    selectedLocale: widget.selectedLocale,
                    onLocaleChanged: widget.onLocaleChanged,
                    onSignOut: FirebaseAuth.instance.signOut,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _deleteTask(int index) async {
    try {
      await _taskRepository.deleteTask(widget.userId, _tasks[index].id);
    } catch (_) {
      if (mounted) _showError('No fue posible eliminar la tarea.');
    }
  }

  Future<void> _toggleTask(int index, bool isCompleted) async {
    await _saveTask(_tasks[index].copyWith(isCompleted: isCompleted));
  }

  Future<void> _saveTask(Task task) async {
    try {
      await _taskRepository.saveTask(widget.userId, task);
    } catch (_) {
      if (mounted) _showError('No fue posible guardar la tarea.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TaskPanel extends StatefulWidget {
  const _TaskPanel({
    required this.isLoading,
    required this.tasks,
    required this.user,
    required this.onAddTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onToggleTask,
    required this.selectedLocale,
    required this.onLocaleChanged,
    required this.onSignOut,
  });

  final bool isLoading;
  final List<Task> tasks;
  final User user;
  final VoidCallback onAddTask;
  final Future<void> Function(int index) onEditTask;
  final Future<void> Function(int index) onDeleteTask;
  final Future<void> Function(int index, bool isCompleted) onToggleTask;
  final Locale selectedLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final Future<void> Function() onSignOut;

  @override
  State<_TaskPanel> createState() => _TaskPanelState();
}

class _TaskPanelState extends State<_TaskPanel> {
  int _selectedTab = 0;

  void _selectTab(int index) {
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: const Color(0xFFF7F9FF),
      elevation: 0,
      borderRadius: BorderRadius.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _NexdoHeader(
            user: widget.user,
            selectedLocale: widget.selectedLocale,
            onLocaleChanged: widget.onLocaleChanged,
            onSignOut: widget.onSignOut,
            onOpenProfile: () => _selectTab(4),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: _TaskContent(
                    isLoading: widget.isLoading,
                    tasks: widget.tasks,
                    greetingName: _displayName(widget.user),
                    userEmail: widget.user.email ?? '',
                    selectedTab: _selectedTab,
                    onAddTask: widget.onAddTask,
                    onEditTask: widget.onEditTask,
                    onDeleteTask: widget.onDeleteTask,
                    onToggleTask: widget.onToggleTask,
                  ),
                ),
                Positioned(
                  right: 18,
                  bottom: 86,
                  child: FloatingActionButton(
                    heroTag: 'add-task-button',
                    tooltip: l10n.addTask,
                    onPressed: widget.onAddTask,
                    backgroundColor: const Color(0xFF08C78B),
                    foregroundColor: const Color(0xFF063D30),
                    elevation: 6,
                    shape: const CircleBorder(),
                    child: const Icon(Icons.add, size: 30),
                  ),
                ),
              ],
            ),
          ),
          _NexdoNavigation(selectedIndex: _selectedTab, onSelected: _selectTab),
        ],
      ),
    );
  }
}

class _NexdoHeader extends StatelessWidget {
  const _NexdoHeader({
    required this.user,
    required this.selectedLocale,
    required this.onLocaleChanged,
    required this.onSignOut,
    required this.onOpenProfile,
  });

  final User user;
  final Locale selectedLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final Future<void> Function() onSignOut;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Reducimos medidas en teléfonos angostos sin crear otra pantalla.
        final compact = constraints.maxWidth < 360;
        return Container(
          height: 76,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF087F5B), Color(0xFF0CB984)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            children: [
              SizedBox(width: compact ? 12 : 22),
              Container(
                height: compact ? 32 : 34,
                width: compact ? 32 : 34,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4169FF), Color(0xFF16D9A0)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Text(
                'NEXDO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 18 : 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .4,
                ),
              ),
              const Spacer(),
              PopupMenuButton<Locale>(
                tooltip: l10n.changeLanguage,
                icon: const Icon(Icons.language_outlined, color: Colors.white),
                onSelected: onLocaleChanged,
                itemBuilder: (context) => const [
                  PopupMenuItem(value: Locale('es'), child: Text('Español')),
                  PopupMenuItem(value: Locale('en'), child: Text('English')),
                  PopupMenuItem(value: Locale('pt'), child: Text('Português')),
                  PopupMenuItem(value: Locale('fr'), child: Text('Français')),
                  PopupMenuItem(value: Locale('de'), child: Text('Deutsch')),
                  PopupMenuItem(value: Locale('it'), child: Text('Italiano')),
                  PopupMenuItem(
                    value: Locale.fromSubtags(
                      languageCode: 'zh',
                      scriptCode: 'Hans',
                    ),
                    child: Text('简体中文'),
                  ),
                  PopupMenuItem(value: Locale('ja'), child: Text('日本語')),
                  PopupMenuItem(value: Locale('ko'), child: Text('한국어')),
                ],
              ),
              IconButton(
                tooltip: 'Cerrar sesión',
                onPressed: onSignOut,
                icon: const Icon(Icons.logout_rounded),
                color: Colors.white,
              ),
              SizedBox(width: compact ? 4 : 6),
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: onOpenProfile,
                child: CircleAvatar(
                  radius: compact ? 16 : 19,
                  backgroundColor: const Color(0xFFE8E8F5),
                  foregroundImage: user.photoURL == null
                      ? null
                      : NetworkImage(user.photoURL!),
                  child: Text(
                    _displayName(user)[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF43516B),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SizedBox(width: compact ? 8 : 18),
            ],
          ),
        );
      },
    );
  }
}

String _displayName(User user) {
  final name = user.displayName?.trim();
  if (name != null && name.isNotEmpty) return name.split(' ').first;
  final email = user.email?.trim();
  if (email != null && email.isNotEmpty) return email.split('@').first;
  return 'Usuario';
}

class _TaskContent extends StatelessWidget {
  const _TaskContent({
    required this.isLoading,
    required this.tasks,
    required this.greetingName,
    required this.userEmail,
    required this.selectedTab,
    required this.onAddTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onToggleTask,
  });

  final bool isLoading;
  final List<Task> tasks;
  final String greetingName;
  final String userEmail;
  final int selectedTab;
  final VoidCallback onAddTask;
  final Future<void> Function(int index) onEditTask;
  final Future<void> Function(int index) onDeleteTask;
  final Future<void> Function(int index, bool isCompleted) onToggleTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0B8B68)),
      );
    }

    final now = DateTime.now();
    // Los tres períodos se calculan con las tareas reales ya sincronizadas
    // desde Firestore, sin crear campos adicionales en la base de datos.
    final dailyProgress = _progressFor(
      tasks,
      (date) => DateUtils.isSameDay(date, now),
    );
    final weekStart = DateUtils.dateOnly(now)
        .subtract(Duration(days: now.weekday - DateTime.monday));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final weeklyProgress = _progressFor(
      tasks,
      (date) => !date.isBefore(weekStart) && date.isBefore(weekEnd),
    );
    final monthlyProgress = _progressFor(
      tasks,
      (date) => date.year == now.year && date.month == now.month,
    );
    final completed = tasks.where((task) => task.isCompleted).length;
    final inProgress = tasks
        .where(
          (task) =>
              !task.isCompleted &&
              task.startsAt != null &&
              !task.startsAt!.isAfter(now) &&
              (task.endsAt == null || !task.endsAt!.isBefore(now)),
        )
        .length;
    final indexedTasks =
        List.generate(
          tasks.length,
          (index) => (index: index, task: tasks[index]),
        )..sort((first, second) {
          final firstDate = first.task.startsAt;
          final secondDate = second.task.startsAt;
          if (firstDate == null && secondDate == null) return 0;
          if (firstDate == null) return 1;
          if (secondDate == null) return -1;
          return firstDate.compareTo(secondDate);
        });
    // Una tarea "por hacer" es cualquier tarea de este usuario que aún no
    // tiene `isCompleted` en Firestore. Incluye tareas futuras y vencidas.
    final pendingTasks = indexedTasks
        .where((item) => !item.task.isCompleted)
        .toList();
    final pending = pendingTasks.length;
    final overdueTasks = indexedTasks
        .where(
          (item) =>
              !item.task.isCompleted &&
              item.task.endsAt != null &&
              item.task.endsAt!.isBefore(now),
        )
        .toList();
    final tomorrow = DateUtils.dateOnly(now).add(const Duration(days: 1));
    final dayAfterTomorrow = tomorrow.add(const Duration(days: 1));
    bool isOverdue(Task task) =>
        !task.isCompleted && task.endsAt != null && task.endsAt!.isBefore(now);
    // Agrupación de agenda creada únicamente con las fechas ya existentes.
    final todayTasks = indexedTasks
        .where(
          (item) =>
              item.task.startsAt != null &&
              DateUtils.isSameDay(item.task.startsAt, now) &&
              !isOverdue(item.task),
        )
        .toList();
    final tomorrowTasks = indexedTasks
        .where(
          (item) =>
              item.task.startsAt != null &&
              DateUtils.isSameDay(item.task.startsAt, tomorrow) &&
              !isOverdue(item.task),
        )
        .toList();
    final futureTasks = indexedTasks
        .where(
          (item) =>
              item.task.startsAt == null ||
              (!item.task.startsAt!.isBefore(dayAfterTomorrow) &&
                  !isOverdue(item.task)),
        )
        .toList();

    final agenda = _AgendaTaskSections(
      today: todayTasks,
      tomorrow: tomorrowTasks,
      future: futureTasks,
      overdue: overdueTasks,
      noDescription: l10n.noDescription,
      deleteTooltip: l10n.deleteTask,
      onEdit: onEditTask,
      onDelete: onDeleteTask,
      onToggle: onToggleTask,
    );

    // Las pestañas usan las mismas tareas sincronizadas: no son botones
    // decorativos y no requieren rutas ni datos ficticios adicionales.
    if (selectedTab == 1) {
      return _TabPage(title: 'Calendario', child: agenda);
    }
    if (selectedTab == 2) {
      return _TabPage(
        title: 'Todas las tareas',
        child: indexedTasks.isEmpty
            ? _EmptyTasks(message: l10n.emptyTaskList)
            : Column(
                children: indexedTasks
                    .map(
                      (item) => _TaskOverviewCard(
                        task: item.task,
                        index: item.index,
                        noDescription: l10n.noDescription,
                        deleteTooltip: l10n.deleteTask,
                        completedSemanticLabel: l10n.markTaskCompleted(
                          item.task.title,
                        ),
                        onEdit: onEditTask,
                        onDelete: onDeleteTask,
                        onToggle: onToggleTask,
                      ),
                    )
                    .toList(),
              ),
      );
    }
    if (selectedTab == 3) {
      return _TabPage(
        title: 'Estadísticas',
        child: Column(
          children: [
            _ProgressCard(progress: dailyProgress, label: 'Progreso diario'),
            const SizedBox(height: 16),
            _ProgressPeriodSummary(
              weekly: weeklyProgress,
              monthly: monthlyProgress,
            ),
            const SizedBox(height: 24),
            _WeeklyFocusCard(tasks: tasks),
          ],
        ),
      );
    }
    if (selectedTab == 4) {
      return _TabPage(
        title: 'Perfil',
        child: _ProfilePanel(name: greetingName, email: userEmail),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final overview = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle('Resumen de tareas'),
                    const SizedBox(height: 14),
                    _TaskSummary(
                      pending: pending,
                      scheduled: inProgress,
                      completed: completed,
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Agenda inteligente'),
                    const SizedBox(height: 12),
                    agenda,
                    const SizedBox(height: 28),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddTask,
                        icon: const Icon(Icons.add_task_rounded),
                        label: const Text('Nueva tarea'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF08C78B),
                          foregroundColor: const Color(0xFF063D30),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
                final progressAndChart = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu productividad',
                      style: TextStyle(
                        color: Color(0xFF17213A),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ProgressCard(
                      progress: dailyProgress,
                      label: 'Progreso diario',
                    ),
                    const SizedBox(height: 16),
                    _ProgressPeriodSummary(
                      weekly: weeklyProgress,
                      monthly: monthlyProgress,
                    ),
                    const SizedBox(height: 28),
                    _WeeklyFocusCard(tasks: tasks),
                  ],
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PersonalWelcome(name: greetingName, today: now),
                    const SizedBox(height: 22),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: progressAndChart),
                          const SizedBox(width: 24),
                          Expanded(child: overview),
                        ],
                      )
                    else ...[
                      progressAndChart,
                      const SizedBox(height: 28),
                      overview,
                    ],
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PersonalWelcome extends StatelessWidget {
  const _PersonalWelcome({required this.name, required this.today});

  final String name;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatFullDate(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          date,
          style: const TextStyle(color: Color(0xFF6B778C), fontSize: 15),
        ),
        const SizedBox(height: 10),
        const Text(
          'Organiza tu día',
          style: TextStyle(
            color: Color(0xFF17213A),
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Cada tarea cuenta para tu progreso, $name.',
          style: const TextStyle(color: Color(0xFF6B778C), fontSize: 16),
        ),
      ],
    );
  }
}

class _TabPage extends StatelessWidget {
  const _TabPage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 104),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(title),
                const SizedBox(height: 18),
                child,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100B2D63),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: const Color(0xFFE1F6EE),
            child: Text(
              name[0].toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF087F5B),
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFF17213A),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email.isEmpty ? 'Cuenta de NEXDO' : email,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 22),
          const Text(
            'Puedes cambiar el idioma desde el icono del globo en el encabezado.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress, required this.label});

  final _TaskProgress progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.value * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160B2D63),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF17213A),
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          // El arco toma el ancho disponible para no recortarse en Android.
          LayoutBuilder(
            builder: (context, constraints) {
              final arcSize = math.min(230.0, constraints.maxWidth);
              final arcHeight = arcSize * 152 / 230;
              return SizedBox(
                height: arcHeight,
                width: arcSize,
                child: CustomPaint(
                  painter: _ProgressArcPainter(progress.value),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: arcHeight * .3),
                      child: Text(
                        '$percent%',
                        style: TextStyle(
                          color: const Color(0xFF17213A),
                          fontSize: arcSize < 190 ? 30 : 38,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Text(
            progress.total == 0
                ? 'No tienes tareas programadas en este período'
                : '${progress.completed} de ${progress.total} tareas completadas',
            style: const TextStyle(color: Color(0xFF66738B), fontSize: 15),
          ),
        ],
      ),
    );
  }
}

/// Resumen calculado a partir de las tareas programadas en un período.
class _TaskProgress {
  const _TaskProgress({required this.completed, required this.total});

  final int completed;
  final int total;

  double get value => total == 0 ? 0 : completed / total;
}

_TaskProgress _progressFor(
  List<Task> tasks,
  bool Function(DateTime date) isInPeriod,
) {
  final periodTasks = tasks
      .where((task) => task.startsAt != null && isInPeriod(task.startsAt!))
      .toList();
  return _TaskProgress(
    completed: periodTasks.where((task) => task.isCompleted).length,
    total: periodTasks.length,
  );
}

class _ProgressPeriodSummary extends StatelessWidget {
  const _ProgressPeriodSummary({required this.weekly, required this.monthly});

  final _TaskProgress weekly;
  final _TaskProgress monthly;

  @override
  Widget build(BuildContext context) {
    final weeklyCard = _CompactProgressCard(
      label: 'Esta semana',
      progress: weekly,
      color: const Color(0xFF16C995),
    );
    final monthlyCard = _CompactProgressCard(
      label: 'Este mes',
      progress: monthly,
      color: const Color(0xFF795BE9),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Dos columnas cuando caben; en móviles estrechos se apilan.
        if (constraints.maxWidth < 320) {
          return Column(
            children: [weeklyCard, const SizedBox(height: 14), monthlyCard],
          );
        }
        return Row(
          children: [
            Expanded(child: weeklyCard),
            const SizedBox(width: 14),
            Expanded(child: monthlyCard),
          ],
        );
      },
    );
  }
}

class _CompactProgressCard extends StatelessWidget {
  const _CompactProgressCard({
    required this.label,
    required this.progress,
    required this.color,
  });

  final String label;
  final _TaskProgress progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.value * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100B2D63),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF526078),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$percent%',
            style: const TextStyle(
              color: Color(0xFF17213A),
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.value,
              minHeight: 7,
              color: color,
              backgroundColor: color.withValues(alpha: .16),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${progress.completed}/${progress.total} completadas',
            style: const TextStyle(color: Color(0xFF6B778C), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TaskSummary extends StatelessWidget {
  const _TaskSummary({
    required this.pending,
    required this.scheduled,
    required this.completed,
  });

  final int pending;
  final int scheduled;
  final int completed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canUseColumns = constraints.maxWidth >= 300;
        final width = canUseColumns
            ? (constraints.maxWidth - 32) / 3
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _SummaryCard(
              width: width,
              label: 'Por hacer',
              value: pending,
              icon: Icons.assignment_turned_in_outlined,
              colors: const [Color(0xFF388BFF), Color(0xFF45BDF2)],
            ),
            _SummaryCard(
              width: width,
              label: 'En curso',
              value: scheduled,
              icon: Icons.sync_rounded,
              colors: const [Color(0xFF22D69A), Color(0xFF58D889)],
            ),
            _SummaryCard(
              width: width,
              label: 'Completadas',
              value: completed,
              icon: Icons.check_circle_outline_rounded,
              colors: const [Color(0xFF9E68F4), Color(0xFF7351ED)],
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.colors,
  });

  final double width;
  final String label;
  final int value;
  final IconData icon;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final dense = width < 160;
    return Container(
      width: width,
      padding: EdgeInsets.all(dense ? 14 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x261D78DB),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          SizedBox(height: dense ? 12 : 20),
          Text(
            label,
            style: TextStyle(color: Colors.white, fontSize: dense ? 13 : 16),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF17213A),
        fontSize: 21,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _SectionTitle(title)),
        if (action.isNotEmpty)
          Text(
            action,
            style: const TextStyle(
              color: Color(0xFF4E39F6),
              fontWeight: FontWeight.w700,
            ),
          ),
        if (action.isNotEmpty) const SizedBox(width: 3),
        if (action.isNotEmpty)
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF4E39F6)),
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF61708A), fontSize: 16),
      ),
    );
  }
}

class _TaskOverviewCard extends StatelessWidget {
  const _TaskOverviewCard({
    required this.task,
    required this.index,
    required this.noDescription,
    required this.deleteTooltip,
    required this.completedSemanticLabel,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  final Task task;
  final int index;
  final String noDescription;
  final String deleteTooltip;
  final String completedSemanticLabel;
  final Future<void> Function(int index) onEdit;
  final Future<void> Function(int index) onDelete;
  final Future<void> Function(int index, bool isCompleted) onToggle;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _taskScheduleLabel(context, task);
    final isCompleted = task.isCompleted;
    final accentColor = isCompleted
        ? const Color(0xFF8257E6)
        : const Color(0xFF08B982);
    final stateBackground = isCompleted
        ? const Color(0xFFECE5FF)
        : const Color(0xFFE0F8F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120C2F5A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onEdit(index),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 13, 8, 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // La casilla conserva la actualización real de `isCompleted`.
              Checkbox(
                value: isCompleted,
                activeColor: accentColor,
                side: const BorderSide(color: Color(0xFF405046), width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                semanticLabel: completedSemanticLabel,
                onChanged: (value) {
                  if (value != null) onToggle(index, value);
                },
              ),
              Container(
                width: 4,
                height: 74,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isCompleted
                            ? const Color(0xFF718097)
                            : const Color(0xFF14213A),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      task.description.isEmpty
                          ? noDescription
                          : task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF697991),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: Color(0xFF5C708C),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            timeLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF5C708C),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PopupMenuButton<String>(
                    tooltip: 'Acciones de tarea',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: Color(0xFF65748B),
                    ),
                    onSelected: (action) {
                      if (action == 'edit') onEdit(index);
                      if (action == 'delete') onDelete(index);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Editar tarea'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(deleteTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: stateBackground,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      isCompleted ? 'Hecha' : 'Pendiente',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _taskScheduleLabel(BuildContext context, Task task) {
  final localizations = MaterialLocalizations.of(context);
  final dates = <String>[];
  if (task.startsAt != null) {
    dates.add(
      'Inicio: ${localizations.formatMediumDate(task.startsAt!)} · '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(task.startsAt!))}',
    );
  }
  if (task.endsAt != null) {
    dates.add(
      'Fin: ${localizations.formatMediumDate(task.endsAt!)} · '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(task.endsAt!))}',
    );
  }
  return dates.isEmpty ? 'Sin fecha programada' : dates.join('\n');
}

class _AgendaTaskSections extends StatelessWidget {
  const _AgendaTaskSections({
    required this.today,
    required this.tomorrow,
    required this.future,
    required this.overdue,
    required this.noDescription,
    required this.deleteTooltip,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  final List<({int index, Task task})> today;
  final List<({int index, Task task})> tomorrow;
  final List<({int index, Task task})> future;
  final List<({int index, Task task})> overdue;
  final String noDescription;
  final String deleteTooltip;
  final Future<void> Function(int index) onEdit;
  final Future<void> Function(int index) onDelete;
  final Future<void> Function(int index, bool isCompleted) onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cada bloque se alimenta de las fechas existentes de las tareas.
        _buildGroup('Hoy', today),
        _buildGroup('Mañana', tomorrow),
        _buildGroup('Próximos días', future),
        _buildGroup('Tareas vencidas', overdue),
        if (today.isEmpty &&
            tomorrow.isEmpty &&
            future.isEmpty &&
            overdue.isEmpty)
          const _EmptyTasks(message: 'No tienes tareas en tu agenda'),
      ],
    );
  }

  Widget _buildGroup(String title, List<({int index, Task task})> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: title, action: '${items.length}'),
          const SizedBox(height: 10),
          ...items.map(
            (item) => _TaskOverviewCard(
              task: item.task,
              index: item.index,
              noDescription: noDescription,
              deleteTooltip: deleteTooltip,
              completedSemanticLabel:
                  'Marcar ${item.task.title} como completada',
              onEdit: onEdit,
              onDelete: onDelete,
              onToggle: onToggle,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyFocusCard extends StatelessWidget {
  const _WeeklyFocusCard({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final days = List.generate(
      5,
      (index) => today.subtract(Duration(days: 4 - index)),
    );
    final values = days
        .map(
          (day) => tasks
              .where(
                (task) =>
                    task.startsAt != null &&
                    DateUtils.isSameDay(task.startsAt, day),
              )
              .length
              .toDouble(),
        )
        .toList();
    final labels = days
        .map(
          (day) => <String>[
            'Lun',
            'Mar',
            'Mié',
            'Jue',
            'Vie',
            'Sáb',
            'Dom',
          ][day.weekday - 1],
        )
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100B2D63),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Enfoque semanal',
                  style: TextStyle(
                    color: Color(0xFF17213A),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.info_outline_rounded, color: Color(0xFF64748B)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: CustomPaint(painter: _WeeklyChartPainter(values)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: labels
                .map(
                  (label) => Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF6B778C),
                      fontSize: 12,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _NexdoNavigation extends StatelessWidget {
  const _NexdoNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120B2D63),
            blurRadius: 14,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          _navigationItems.length,
          (index) => Expanded(
            child: _BottomNavItem(
              item: _navigationItems[index],
              selected: selectedIndex == index,
              onTap: () => onSelected(index),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem {
  const _NavigationItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

const _navigationItems = [
  _NavigationItem('Inicio', Icons.home_outlined),
  _NavigationItem('Calendario', Icons.calendar_month_outlined),
  _NavigationItem('Tareas', Icons.task_alt_outlined),
  _NavigationItem('Estadísticas', Icons.bar_chart_outlined),
  _NavigationItem('Perfil', Icons.person_outline_rounded),
];

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF087F5B) : const Color(0xFF64748B);
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: color, size: 25),
          const SizedBox(height: 3),
          Text(
            item.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressArcPainter extends CustomPainter {
  const _ProgressArcPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height + 22),
      width: math.min(size.width - 36, 176),
      height: math.min(size.width - 36, 176),
    );
    const start = math.pi;
    const sweep = math.pi;
    final background = Paint()
      ..color = const Color(0xFFE2E9F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 19
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, background);
    if (progress > 0) {
      final foreground = Paint()
        ..shader = const SweepGradient(
          startAngle: math.pi,
          endAngle: math.pi * 2,
          colors: [Color(0xFF3C74FF), Color(0xFF1DD8A0)],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 19
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, sweep * progress, false, foreground);
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _WeeklyChartPainter extends CustomPainter {
  const _WeeklyChartPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    final plot = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final grid = Paint()
      ..color = const Color(0xFFDDE5F1)
      ..strokeWidth = 1;
    for (var line = 1; line < 4; line++) {
      final y = plot.top + plot.height * line / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }
    final maximum = math.max(1.0, values.fold<double>(0, math.max));
    final points = List.generate(values.length, (index) {
      final x = plot.left + plot.width * index / math.max(1, values.length - 1);
      final y =
          plot.bottom -
          (values[index] / maximum) * (plot.height * .78) -
          plot.height * .08;
      return Offset(x, y);
    });
    if (points.length < 2) return;
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final current = points[index];
      final midpoint = Offset(
        (previous.dx + current.dx) / 2,
        (previous.dy + current.dy) / 2,
      );
      linePath.quadraticBezierTo(
        previous.dx,
        previous.dy,
        midpoint.dx,
        midpoint.dy,
      );
    }
    linePath.lineTo(points.last.dx, points.last.dy);
    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, plot.bottom)
      ..lineTo(points.first.dx, plot.bottom)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF15C996).withValues(alpha: .30),
            Colors.transparent,
          ],
        ).createShader(plot),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFF12C696)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 5, Paint()..color = const Color(0xFF12C696));
      canvas.drawCircle(point, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyChartPainter oldDelegate) =>
      oldDelegate.values != values;
}
