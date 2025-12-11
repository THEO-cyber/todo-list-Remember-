class Todo {
  final int? id;
  final String title;
  final String description;
  final bool done;
  final int priority; // 0 low, 1 medium, 2 high
  final String? dueAtIso; // ISO string or null
  final int createdAt;

  Todo({
    this.id,
    required this.title,
    required this.description,
    required this.done,
    required this.priority,
    this.dueAtIso,
    required this.createdAt,
  });

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    bool? done,
    int? priority,
    String? dueAtIso,
    int? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      done: done ?? this.done,
      priority: priority ?? this.priority,
      dueAtIso: dueAtIso ?? this.dueAtIso,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'done': done ? 1 : 0,
      'priority': priority,
      'dueAtIso': dueAtIso,
      'createdAt': createdAt,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> m) {
    return Todo(
      id: m['id'] as int?,
      title: m['title'] as String,
      description: m['description'] as String,
      done: (m['done'] as int) == 1,
      priority: m['priority'] as int,
      dueAtIso: m['dueAtIso'] as String?,
      createdAt: m['createdAt'] as int,
    );
  }
}
