import 'dart:convert';
import 'package:firebasetodo/Model/taskmodel.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class TaskApiService {
static const String _baseUrl =
    'https://task-for-hiring-default-rtdb.firebaseio.com/';

  Future<Map<String, String>> _getAuthHeaders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');
    final token = await user.getIdToken();
    return {
      'uid': user.uid,
      'token': token!,
    };
  }

  String _tasksUrl(String uid, String token) =>
      '$_baseUrl/users/$uid/tasks.json?auth=$token';

  String _taskUrl(String uid, String taskId, String token) =>
      '$_baseUrl/users/$uid/tasks/$taskId.json?auth=$token';

  Future<List<Task>> fetchTasks() async {
    final auth = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse(_tasksUrl(auth['uid']!, auth['token']!)),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch tasks: ${response.body}');
    }

    final data = json.decode(response.body);
    if (data == null) return [];

    return (data as Map<dynamic, dynamic>)
        .entries
        .map((e) => Task.fromJson(e.key, e.value))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Task> addTask(String title, String description) async {
    final auth = await _getAuthHeaders();
    final newTask = Task(
      id: '',
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );

    final response = await http.post(
      Uri.parse(_tasksUrl(auth['uid']!, auth['token']!)),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(newTask.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add task: ${response.body}');
    }

    final responseData = json.decode(response.body);
    return Task.fromJson(responseData['name'], newTask.toJson());
  }

  Future<void> updateTask(Task task) async {
    final auth = await _getAuthHeaders();
    final response = await http.patch(
      Uri.parse(_taskUrl(auth['uid']!, task.id, auth['token']!)),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(task.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update task: ${response.body}');
    }
  }

  Future<void> toggleComplete(String taskId, bool isCompleted) async {
    final auth = await _getAuthHeaders();
    final response = await http.patch(
      Uri.parse(_taskUrl(auth['uid']!, taskId, auth['token']!)),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'isCompleted': isCompleted}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to toggle task: ${response.body}');
    }
  }

  // ── DELETE task ────────────────────────────────────────────────────────
  Future<void> deleteTask(String taskId) async {
    final auth = await _getAuthHeaders();
    final response = await http.delete(
      Uri.parse(_taskUrl(auth['uid']!, taskId, auth['token']!)),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task: ${response.body}');
    }
  }
}