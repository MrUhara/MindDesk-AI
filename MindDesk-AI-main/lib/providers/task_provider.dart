/// task_provider.dart
/// State management for the tasks module using Provider.
/// Uses a Firestore real-time stream — changes reflect instantly in UI.

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ─── State ────────────────────────────────────────────────────────────
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<TaskModel>>? _taskSubscription;

  // ─── Getters ──────────────────────────────────────────────────────────

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Tasks due today
  List<TaskModel> get todayTasks {
    final today = DateTime.now();
    return _tasks.where((t) {
      if (t.deadline == null) return false;
      return t.deadline!.year == today.year &&
          t.deadline!.month == today.month &&
          t.deadline!.day == today.day;
    }).toList();
  }

  /// Count of completed tasks
  int get completedCount =>
      _tasks.where((t) => t.status == 'Completed').length;

  /// Count of pending tasks (To Do + In Progress)
  int get pendingCount =>
      _tasks.where((t) => t.status != 'Completed').length;

  // ─── Load Tasks (subscribe to Firestore real-time stream) ─────────────
  Future<void> loadTasks(String userId) async {
    // Cancel any existing subscription before creating a new one
    // This prevents duplicate listeners if loadTasks is called multiple times
    _taskSubscription?.cancel();

    _isLoading = true;
    notifyListeners();

    _taskSubscription = _firestoreService.getTasks(userId).listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        notifyListeners(); // ← UI rebuilds instantly when Firestore changes
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // ─── Add Task ─────────────────────────────────────────────────────────
  Future<void> addTask({
    required String userId,
    required String title,
    String description = '',
    DateTime? deadline,
    String priority = 'Medium',
    String status = 'To Do',
  }) async {
    try {
      final task = TaskModel(
        id: '', // Firestore will assign a real ID upon .add()
        userId: userId,
        title: title,
        description: description,
        deadline: deadline,
        priority: priority,
        status: status,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addTask(task);
      // No need to call notifyListeners() — the Firestore stream does it
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ─── Update Task ──────────────────────────────────────────────────────
  Future<void> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      await _firestoreService.updateTask(taskId, data);
      // No need to call notifyListeners() — the Firestore stream does it
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ─── Update Task Status ───────────────────────────────────────────────
  Future<void> updateTaskStatus(String taskId, String status) async {
    await updateTask(taskId, {'status': status});
  }

  // ─── Delete Task ──────────────────────────────────────────────────────
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestoreService.deleteTask(taskId);
      // No need to call notifyListeners() — the Firestore stream does it
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Cancels subscriptions and clears data. Called on logout.
  void clearData() {
    _taskSubscription?.cancel();
    _taskSubscription = null;
    _tasks = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _taskSubscription?.cancel(); // Clean up stream when provider is disposed
    super.dispose();
  }
}
