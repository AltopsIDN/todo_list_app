const String tableTodo = "todos";

class TodoFields {
  static const String id = "id";
  static const String title = "title";
  static const String category = "category";
  static const String priority = "priority";
  static const String days = "days";
  static const String isCompleted = "isCompleted";
  static const String time = "time";
}

class Todo {
  final int? id;
  final String title;
  final String category;
  final String priority;
  final String days;
  final bool isCompleted;
  final DateTime createdTime;

  Todo({
    this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.days,
    required this.isCompleted,
    required this.createdTime,
  });

  static Todo fromMap(Map<String, Object?> map) {
    return Todo(
        id: map["id"] as int?,
        title: map["title"] as String,
        category: map[TodoFields.category] as String,
        priority: map[TodoFields.priority] as String,
        days: map[TodoFields.days] as String,
        isCompleted: map[TodoFields.isCompleted] == 1,
        createdTime: DateTime.parse(map[TodoFields.time] as String)
    );
  }

  Map<String, Object?> toMap() => {
    TodoFields.id: id,
    TodoFields.title: title,
    TodoFields.category: category,
    TodoFields.priority: priority,
    TodoFields.days: days,
    TodoFields.isCompleted: isCompleted ? 1 : 0,
    TodoFields.time : createdTime.toIso8601String()
  };

}