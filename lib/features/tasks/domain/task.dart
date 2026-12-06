import '../../../core/json/json_read.dart';

/// One to-do item.
class Task {
  const Task({required this.id, required this.userId, required this.title, required this.completed});

  final int id;
  final int userId;
  final String title;
  final bool completed;

  Task copyWith({bool? completed}) => Task(id: id, userId: userId, title: title, completed: completed ?? this.completed);

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: readInt(j['id']),
    userId: readInt(j['userId']),
    title: '${j['title'] ?? ''}',
    completed: j['completed'] == true,
  );
}
