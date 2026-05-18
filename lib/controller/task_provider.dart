import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test1/model/task_model.dart';

class TaskProvider with ChangeNotifier {
  List<Task> tasks = [];

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('tasks');

    if (data != null) {
      try {
        List decoded = json.decode(data);
        tasks = decoded.map((e) => Task.fromMap(e)).toList();
      } catch (e) {
        tasks = [];
      }
    }

    notifyListeners();
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(tasks.map((e) => e.toMap()).toList());
    await prefs.setString('tasks', data);
  }

  Future<void> addTask(String title) async {
    tasks.add(Task(id: DateTime.now().toString(), title: title));
    await saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    await saveTasks();
    notifyListeners();
  }

  Future<void> editTask(String id, String newTitle) async {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      tasks[index].title = newTitle;
      await saveTasks();
      notifyListeners();
    }
  }
}
