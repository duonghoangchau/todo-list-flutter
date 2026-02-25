class Todo {
  final int id;
  final int userId;
  final String title;
  final String? description;
  final String? dueDate;
  final String priority;
  final bool isCompleted;
  final String createdAt;

  Todo({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.dueDate,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      description: json['description'],
      dueDate: json['due_date'],
      priority: json['priority'] ?? 'medium',
      isCompleted: json['is_completed'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }
}
