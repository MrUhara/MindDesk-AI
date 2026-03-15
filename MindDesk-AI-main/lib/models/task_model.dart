/// task_model.dart
/// Data model representing a task in MindDesk AI.
/// Maps to the 'tasks' collection: tasks/{taskId}

class TaskModel {
  final String id;          // Firestore document ID
  final String userId;      // Owner's Firebase UID
  final String title;       // Task title
  final String description; // Detailed task description
  final DateTime? deadline; // Optional deadline
  final String priority;    // 'Low' | 'Medium' | 'High'
  final String status;      // 'To Do' | 'In Progress' | 'Completed'
  final DateTime createdAt;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    this.deadline,
    this.priority = 'Medium',
    this.status = 'To Do',
    required this.createdAt,
  });

  // ─── Factory: Build from Firestore document ───────────────────────────
  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    return TaskModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      priority: map['priority'] ?? 'Medium',
      status: map['status'] ?? 'To Do',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  // ─── Convert to Firestore map ─────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'deadline': deadline?.millisecondsSinceEpoch,
      'priority': priority,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // ─── CopyWith for immutable updates ──────────────────────────────────
  TaskModel copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    String? priority,
    String? status,
  }) {
    return TaskModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  // Convenience getter to check if task is overdue
  bool get isOverdue {
    if (deadline == null) return false;
    return deadline!.isBefore(DateTime.now()) &&
        status != 'Completed';
  }
}
