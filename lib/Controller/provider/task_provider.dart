import 'package:firebasetodo/Controller/service/taskapiservice.dart';
import 'package:firebasetodo/Model/taskmodel.dart';
import 'package:flutter/material.dart';

enum TaskFilter { all, active, completed }

class TaskProvider extends ChangeNotifier {
  final TaskApiService _api = TaskApiService();

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  bool isLoading = false;
  String? errorMessage;

  List<Task> get filteredTasks {
    switch (_filter) {
      case TaskFilter.active:
        return _tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        return _tasks.where((t) => t.isCompleted).toList();
      default:
        return List.from(_tasks);
    }
  }

  TaskFilter get filter => _filter;
  int get totalTasks => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> fetchTasks() async {
    _setLoading(true);
    try {
      _tasks = await _api.fetchTasks();
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTask(String title, String description) async {
    try {
      final task = await _api.addTask(title, description);
      _tasks.insert(0, task);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> editTask(String id, String title, String description) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final old = _tasks[index];
    _tasks[index].title = title;
    _tasks[index].description = description;
    notifyListeners();

    try {
      await _api.updateTask(_tasks[index]);
    } catch (e) {
      _tasks[index].title = old.title;
      _tasks[index].description = old.description;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleComplete(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    _tasks[index].isCompleted = !_tasks[index].isCompleted;
    notifyListeners();

    try {
      await _api.toggleComplete(id, _tasks[index].isCompleted);
    } catch (e) {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final removed = _tasks.removeAt(index);
    notifyListeners();

    try {
      await _api.deleteTask(id);
    } catch (e) {
      _tasks.insert(index, removed);
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}