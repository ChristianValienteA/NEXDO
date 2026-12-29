import 'package:material_ui/material_ui.dart';

/// Datos de una tarea recogidos por [NexdoTaskForm].
class NexdoTaskDraft {
  const NexdoTaskDraft({
    required this.title,
    required this.description,
    required this.start,
    required this.end,
  });

  final String title;
  final String description;
  final DateTime start;
  final DateTime end;
}

/// Formulario adaptable para crear o editar tareas en NEXDO.
class NexdoTaskForm extends StatefulWidget {
  const NexdoTaskForm({
    super.key,
    required this.onSave,
    this.initialTitle = '',
    this.initialDescription = '',
    this.initialStart,
    this.initialEnd,
    this.previewMode = false,
  });

  final Future<void> Function(NexdoTaskDraft) onSave;
  final String initialTitle;
  final String initialDescription;
  final DateTime? initialStart;
  final DateTime? initialEnd;
  final bool previewMode;

  @override
  State<NexdoTaskForm> createState() => _NexdoTaskFormState();
}

class _NexdoTaskFormState extends State<NexdoTaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateTime _start;
  late DateTime _end;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
    _start = widget.initialStart ?? DateTime.now();
    _end = widget.initialEnd ?? _start.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(BuildContext context, DateTime value) {
    final material = MaterialLocalizations.of(context);
    return '${material.formatMediumDate(value)} · '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
  }

  Future<void> _selectDateTime(bool isStart) async {
    final current = isStart ? _start : _end;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (!mounted || time == null) return;

    setState(() {
      final selected = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      if (isStart) {
        _start = selected;
      } else {
        _end = selected;
      }
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_end.isAfter(_start)) {
      _showMessage('La fecha de finalización debe ser posterior al inicio.');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        NexdoTaskDraft(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          start: _start,
          end: _end,
        ),
      );
      if (!mounted) return;
      _showMessage(
        widget.previewMode
            ? 'Vista previa: no se guardaron datos en Firebase.'
            : 'Tarea guardada correctamente.',
      );
    } catch (_) {
      if (mounted) {
        _showMessage('No fue posible guardar la tarea. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF087F5B)),
      alignLabelWithHint: true,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD6E1DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF087F5B), width: 2),
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }

  Widget _dateButton({
    required String label,
    required DateTime date,
    required bool isStart,
  }) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: _isSaving ? null : () => _selectDateTime(isStart),
        icon: Icon(isStart ? Icons.calendar_month : Icons.event_available),
        label: Text(
          '$label: ${_formatDate(context, date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF087F5B),
          side: const BorderSide(color: Color(0xFF087F5B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _illustration(bool wide) {
    return Container(
      height: wide ? 164 : 132,
      width: wide ? 320 : double.infinity,
      constraints: const BoxConstraints(maxWidth: 390),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F6E7),
        borderRadius: BorderRadius.circular(58),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(
            Icons.eco_rounded,
            size: wide ? 46 : 32,
            color: const Color(0xFF16A34A),
          ),
          Container(
            width: wide ? 136 : 114,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFF087F5B), width: 3),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22047857),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.task_alt, color: Color(0xFF087F5B), size: 28),
                SizedBox(height: 5),
                Icon(
                  Icons.check_box_rounded,
                  color: Color(0xFF059669),
                  size: 21,
                ),
                Icon(
                  Icons.check_box_rounded,
                  color: Color(0xFF059669),
                  size: 21,
                ),
              ],
            ),
          ),
          Icon(
            Icons.coffee_rounded,
            size: wide ? 44 : 32,
            color: const Color(0xFF047857),
          ),
        ],
      ),
    );
  }

  Widget _hero(bool wide) {
    final isEditing = widget.initialTitle.isNotEmpty;
    final heading = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          isEditing ? 'Editar tarea' : 'Nueva tarea',
          textAlign: wide ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            fontSize: wide ? 36 : 27,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF17212B),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Organiza lo que quieres hacer después.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 56 : 18,
        vertical: wide ? 22 : 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF0FFF6), Color(0xFFC5F2DC)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(42),
          bottomRight: Radius.circular(42),
        ),
      ),
      child: wide
          ? Row(
              children: [
                Expanded(child: heading),
                _illustration(true),
              ],
            )
          : Column(
              children: [
                heading,
                const SizedBox(height: 18),
                _illustration(false),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF078763),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'NEXDO',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 4),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            return SingleChildScrollView(
              child: Column(
                children: [
                  _hero(wide),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 40 : 18,
                          vertical: 24,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _titleController,
                                enabled: !_isSaving,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: _inputDecoration(
                                  'Título de la tarea',
                                  Icons.label_outline,
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Escribe el título de la tarea.'
                                    : null,
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _descriptionController,
                                enabled: !_isSaving,
                                minLines: 3,
                                maxLines: 5,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: _inputDecoration(
                                  'Descripción de la tarea',
                                  Icons.description_outlined,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (wide)
                                Row(
                                  children: [
                                    Expanded(
                                      child: _dateButton(
                                        label: 'Inicio',
                                        date: _start,
                                        isStart: true,
                                      ),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      child: _dateButton(
                                        label: 'Fin',
                                        date: _end,
                                        isStart: false,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Column(
                                  children: [
                                    _dateButton(
                                      label: 'Inicio',
                                      date: _start,
                                      isStart: true,
                                    ),
                                    const SizedBox(height: 12),
                                    _dateButton(
                                      label: 'Fin',
                                      date: _end,
                                      isStart: false,
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 28),
                              SizedBox(
                                height: 56,
                                child: FilledButton.icon(
                                  onPressed: _isSaving ? null : _saveTask,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF078763),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  icon: _isSaving
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.check),
                                  label: Text(
                                    _isSaving
                                        ? 'Guardando...'
                                        : 'Guardar tarea',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
