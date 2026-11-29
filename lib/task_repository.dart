import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task.dart';

class TaskRepository {
  static const _localStorageKey = 'nexdo_tasks';
  final FirebaseFirestore _firestore;

  TaskRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _tasksFor(String userId) =>
      _firestore.collection('users').doc(userId).collection('tasks');

  Stream<List<Task>> watchTasks(String userId) =>
      _tasksFor(userId)
          .orderBy('sortAt')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(
                  (document) =>
                      Task.fromJson({...document.data(), 'id': document.id}),
                )
                .toList(),
          );

  Future<void> saveTask(String userId, Task task) =>
      _tasksFor(userId)
          .doc(task.id)
          .set(task.toFirestore(), SetOptions(merge: true));

  Future<void> deleteTask(String userId, String taskId) =>
      _tasksFor(userId).doc(taskId).delete();

  /// Sube una única vez las tareas que existían en el dispositivo antes de
  /// activar Firebase. Cada dispositivo mantiene su propio indicador.
  Future<void> migrateLocalTasksIfNeeded(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final migrationKey = 'nexdo_tasks_migrated_$userId';
    if (preferences.getBool(migrationKey) ?? false) return;

    final storedTasks = preferences.getStringList(_localStorageKey) ?? [];
    if (storedTasks.isNotEmpty) {
      final batch = _firestore.batch();
      for (final storedTask in storedTasks) {
        final task = Task.fromJson(
          jsonDecode(storedTask) as Map<String, dynamic>,
        );
        if (task.id.isNotEmpty) {
          batch.set(
            _tasksFor(userId).doc(task.id),
            task.toFirestore(),
            SetOptions(merge: true),
          );
        }
      }
      await batch.commit();
    }

    await preferences.setBool(migrationKey, true);
  }
}
