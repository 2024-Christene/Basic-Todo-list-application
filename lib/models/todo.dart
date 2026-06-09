class Todo {
  String title;
  String category;
  String priority;
  bool isDone;
  DateTime? dueDate;

  Todo({
    required this.title,
    required this.category,
    required this.priority,
    this.isDone = false,
    this.dueDate,
  });
}