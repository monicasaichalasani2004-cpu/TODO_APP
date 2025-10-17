class Task {
  String id;
  String name;
  bool completed;
  String priority; // "Low","Medium","High"

  Task({
    required this.id,
    required this.name,
    this.completed = false,
    this.priority = 'Medium',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'completed': completed,
    'priority': priority,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    name: json['name'],
    completed: json['completed'],
    priority: json['priority'] ?? 'Medium',
  );
}
