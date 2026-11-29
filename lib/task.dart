class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.startsAt,
    this.endsAt,
  });

  Task copyWith({bool? isCompleted}) => Task(
    id: id,
    title: title,
    description: description,
    isCompleted: isCompleted ?? this.isCompleted,
    startsAt: startsAt,
    endsAt: endsAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
    'startsAt': startsAt?.toIso8601String(),
    'endsAt': endsAt?.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    final legacyScheduledAt = json['scheduledAt'] as String?;

    return Task(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      startsAt: DateTime.tryParse(
        json['startsAt'] as String? ?? legacyScheduledAt ?? '',
      ),
      endsAt: DateTime.tryParse(json['endsAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
    'startsAt': startsAt?.toIso8601String(),
    'endsAt': endsAt?.toIso8601String(),
    // Todas las tareas tienen un valor de orden, incluso las creadas antes de
    // que la fecha fuera obligatoria en la aplicación.
    'sortAt': startsAt?.toIso8601String() ?? '',
  };
}
