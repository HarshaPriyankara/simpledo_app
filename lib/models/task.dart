import '../core/utils.dart';

class Task {
  final String id;
  String title;
  String projectId;
  bool isCompleted;
  bool isFavorite;
  DateTime? dueDate;

  Task({
    required this.id,
    required this.title,
    required this.projectId,
    this.isCompleted = false,
    this.isFavorite = false,
    this.dueDate,
  });

  /// Overdue = not finished and the due date is before today.
  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return dueDate!.isBefore(today);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'projectId': projectId,
        'isCompleted': isCompleted,
        'isFavorite': isFavorite,
        'dueDate': dueDate?.toIso8601String(),
      };

  // Tolerant of the old format (no id / projectId / dueDate).
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String? ?? newId(),
        title: json['title'] as String? ?? '',
        projectId: json['projectId'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
        isFavorite: json['isFavorite'] as bool? ?? false,
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.tryParse(json['dueDate'] as String),
      );
}
