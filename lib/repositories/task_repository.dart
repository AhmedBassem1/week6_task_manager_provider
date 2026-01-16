import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Repository interface for task data operations
/// 
/// Follows the Repository pattern from clean architecture,
/// abstracting data source implementation details.
abstract class ITaskRepository {
  Future<List<Task>> getAllTasks();
  Future<void> saveTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String taskId);
  Future<void> deleteAllTasks();
}

/// Implementation of TaskRepository using SharedPreferences
/// 
/// This class handles all data persistence operations for tasks.
/// It stores tasks as JSON in SharedPreferences.
class TaskRepository implements ITaskRepository {
  static const String _tasksKey = 'tasks';

  @override
  Future<List<Task>> getAllTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);
      
      if (tasksJson == null || tasksJson.isEmpty) {
        return [];
      }

      final List<dynamic> tasksList = json.decode(tasksJson) as List<dynamic>;
      return tasksList
          .map((taskJson) => Task.fromJson(taskJson as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Return empty list on error to prevent crashes
      return [];
    }
  }

  @override
  Future<void> saveTask(Task task) async {
    final tasks = await getAllTasks();
    tasks.add(task);
    await _saveAllTasks(tasks);
  }

  @override
  Future<void> updateTask(Task task) async {
    final tasks = await getAllTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    
    if (index != -1) {
      tasks[index] = task;
      await _saveAllTasks(tasks);
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final tasks = await getAllTasks();
    tasks.removeWhere((task) => task.id == taskId);
    await _saveAllTasks(tasks);
  }

  @override
  Future<void> deleteAllTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tasksKey);
  }

  /// Private helper method to save all tasks
  Future<void> _saveAllTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = json.encode(
      tasks.map((task) => task.toJson()).toList(),
    );
    await prefs.setString(_tasksKey, tasksJson);
  }
}
