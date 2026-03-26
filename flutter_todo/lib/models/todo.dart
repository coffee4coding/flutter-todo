class Todo {
  final String id;
  String title;
  String? note;
  bool isDone;
  final DateTime createdAt;
  String priority; // 'low', 'medium', 'high'

  Todo({
    required this.id,
    required this.title,
    this.note,
    this.isDone = false,
    required this.createdAt,
    this.priority = 'medium',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
        'priority': priority,
      };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'],
        title: json['title'],
        note: json['note'],
        isDone: json['isDone'] ?? false,
        createdAt: DateTime.parse(json['createdAt']),
        priority: json['priority'] ?? 'medium',
      );

  Todo copyWith({
    String? title,
    String? note,
    bool? isDone,
    String? priority,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
      priority: priority ?? this.priority,
    );
  }
}
