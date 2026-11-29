import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'task.dart';

/// Programa recordatorios locales en Android para las tareas de NEXDO.
///
/// Los recordatorios se muestran 15 minutos antes de la hora de inicio y se
/// actualizan cada vez que cambia la lista de tareas en Firestore.
class ReminderService {
  ReminderService._();

  static const _reminderOffset = Duration(minutes: 15);
  static const _channelId = 'task_reminders';
  static const _channelName = 'Recordatorios de tareas';
  static const _channelDescription = 'Avisos de las tareas próximas de NEXDO';

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static Future<void>? _initialization;

  static bool get _isSupportedPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> initialize() {
    if (!_isSupportedPlatform) return Future<void>.value();
    return _initialization ??= _initialize();
  }

  static Future<void> _initialize() async {
    tz.initializeTimeZones();

    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      // Si no se puede detectar la zona horaria, el paquete usa UTC como
      // alternativa segura y la app sigue funcionando.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _notifications.initialize(settings: settings);

    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
  }

  /// Elimina los recordatorios anteriores y crea los correspondientes a las
  /// tareas pendientes que empiezan dentro de más de 15 minutos.
  static Future<void> syncTaskReminders(List<Task> tasks) async {
    if (!_isSupportedPlatform) return;

    try {
      await initialize();
      await _notifications.cancelAll();

      final now = DateTime.now();
      for (final task in tasks) {
        final startsAt = task.startsAt;
        if (task.isCompleted || startsAt == null) continue;

        final reminderAt = startsAt.subtract(_reminderOffset);
        if (!reminderAt.isAfter(now)) continue;

        await _notifications.zonedSchedule(
          id: _notificationIdFor(task.id),
          title: 'Recordatorio: ${task.title}',
          body: 'Tu tarea comienza en 15 minutos.',
          scheduledDate: tz.TZDateTime.from(reminderAt, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: task.id,
        );
      }
    } catch (_) {
      // Una alerta fallida no debe impedir que las tareas se carguen o guarden.
    }
  }

  static int _notificationIdFor(String taskId) {
    var hash = 0;
    for (final codeUnit in taskId.codeUnits) {
      hash = ((hash * 31) + codeUnit) & 0x3fffffff;
    }
    return hash;
  }
}
