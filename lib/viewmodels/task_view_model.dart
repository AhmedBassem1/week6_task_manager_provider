import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

/// TaskViewModel extends ChangeNotifier for Provider state management.
/// 
/// This ViewModel follows MVVM architecture principles:
/// - Single Responsibility: Manages task-related state and operations
/// - Separation of Concerns: UI logic separated from business logic
/// - Testability: Repository can be easily mocked
/// 
/// Responsibilities:
/// - Add task
/// - Update task
/// - Delete task
/// - Toggle task completion
/// - Maintain single source of truth for tasks
class TaskViewModel extends ChangeNotifier {
  final ITaskRepository _repository;
  
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  TaskViewModel(this._repository) {
    _loadTasks();
  }

  /// Getter for tasks list (read-only)
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Getter for loading state
  bool get isLoading => _isLoading;

  /// Getter for error state
  String? get error => _error;

  /// Getter for completed tasks count
  int get completedCount => _tasks.where((task) => task.isCompleted).length;

  /// Getter for pending tasks count
  int get pendingCount => _tasks.where((task) => !task.isCompleted).length;

  /// Load tasks from repository
  Future<void> _loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _repository.getAllTasks();
      // Sort by creation date (newest first)
      _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _error = null;
    } catch (e) {
      _error = 'Failed to load tasks: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new task
  /// 
  /// Validates that title is not empty before adding.
  /// Returns true if successful, false otherwise.
  Future<bool> addTask({
    required String title,
    String? description,
  }) async {
    // Validation
    if (title.trim().isEmpty) {
      _error = 'Task title cannot be empty';
      notifyListeners();
      return false;
    }

    _error = null;
    notifyListeners();

    try {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
        description: description?.trim(),
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      await _repository.saveTask(newTask);
      _tasks.insert(0, newTask); // Add to beginning for newest first
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update an existing task
  /// 
  /// Validates that title is not empty before updating.
  /// Returns true if successful, false otherwise.
  Future<bool> updateTask({
    required String taskId,
    required String title,
    String? description,
  }) async {
    // Validation
    if (title.trim().isEmpty) {
      _error = 'Task title cannot be empty';
      notifyListeners();
      return false;
    }

    _error = null;
    notifyListeners();

    try {
      final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
      if (taskIndex == -1) {
        _error = 'Task not found';
        notifyListeners();
        return false;
      }

      final updatedTask = _tasks[taskIndex].copyWith(
        title: title.trim(),
        description: description?.trim(),
      );

      await _repository.updateTask(updatedTask);
      _tasks[taskIndex] = updatedTask;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Delete a task
  Future<bool> deleteTask(String taskId) async {
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteTask(taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Toggle task completion status
  Future<bool> toggleTaskCompletion(String taskId) async {
    _error = null;
    notifyListeners();

    try {
      final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
      if (taskIndex == -1) {
        _error = 'Task not found';
        notifyListeners();
        return false;
      }

      final updatedTask = _tasks[taskIndex].copyWith(
        isCompleted: !_tasks[taskIndex].isCompleted,
      );

      await _repository.updateTask(updatedTask);
      _tasks[taskIndex] = updatedTask;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to toggle task: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Clear all tasks
  Future<void> clearAllTasks() async {
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteAllTasks();
      _tasks.clear();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear tasks: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Refresh tasks from repository
  Future<void> refreshTasks() async {
    await _loadTasks();
  }
}
