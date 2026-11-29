import 'package:flutter_test/flutter_test.dart';

import 'package:nexdo/task.dart';

void main() {
  test('guarda inicio y finalización, y migra la fecha anterior', () {
    final startsAt = DateTime(2026, 11, 6, 9);
    final endsAt = DateTime(2026, 11, 6, 10);
    final task = Task(
      id: '1',
      title: 'Nexdo',
      description: 'Probar fechas',
      startsAt: startsAt,
      endsAt: endsAt,
    );

    final restoredTask = Task.fromJson(task.toJson());
    final legacyTask = Task.fromJson({
      'id': '2',
      'title': 'Tarea anterior',
      'description': '',
      'scheduledAt': startsAt.toIso8601String(),
    });

    expect(restoredTask.startsAt, startsAt);
    expect(restoredTask.endsAt, endsAt);
    expect(legacyTask.startsAt, startsAt);
    expect(legacyTask.endsAt, isNull);
  });

  test('conserva los datos necesarios para sincronizar una tarea', () {
    final task = Task(
      id: 'cloud-id',
      title: 'Sincronizar NEXDO',
      description: 'Prueba de Firestore',
      startsAt: DateTime(2026, 11, 8, 12),
      endsAt: DateTime(2026, 11, 8, 13),
    );

    final remote = task.toFirestore();

    expect(remote['sortAt'], task.startsAt!.toIso8601String());
    expect(remote['isCompleted'], isFalse);
    expect(remote['title'], 'Sincronizar NEXDO');
  });
}
