import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskController extends ChangeNotifier {
  final _db = DatabaseService();
  List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  Future<void> loadTasks() async {
    _tasks = await _db.getTasks();
    notifyListeners();
  }

  Future<void> addTask(String title, String description) async {
    final t = Task(title: title.trim(), description: description.trim());
    final id = await _db.insertTask(t);
    _tasks.insert(0, t.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateTaskContent(Task task, String title, String description) async {
    final updated = task.copyWith(title: title.trim(), description: description.trim());
    await _db.updateTask(updated);
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _tasks[i] = updated;
      notifyListeners();
    }
  }

  Future<void> toggleComplete(Task task) async {
    final updated = task.copyWith(completed: !task.completed);
    await _db.updateTask(updated);
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _tasks[i] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}