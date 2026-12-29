import 'package:material_ui/material_ui.dart';

import 'package:nexdo/task.dart';
import 'package:nexdo/widgets/nexdo_task_form.dart';

/// Conecta el formulario reutilizable con el modelo de tareas de NEXDO.
class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task;

  @override
  Widget build(BuildContext context) {
    return NexdoTaskForm(
      initialTitle: task?.title ?? '',
      initialDescription: task?.description ?? '',
      initialStart: task?.startsAt,
      initialEnd: task?.endsAt,
      onSave: (draft) async {
        if (!context.mounted) return;
        Navigator.pop(
          context,
          Task(
            id: task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
            title: draft.title,
            description: draft.description,
            startsAt: draft.start,
            endsAt: draft.end,
            isCompleted: task?.isCompleted ?? false,
          ),
        );
      },
    );
  }
}
