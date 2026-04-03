import 'dart:collection';

import 'package:flutter/foundation.dart';

class TaskBoardController extends ChangeNotifier {
  final List<MustDoTask> _tasks = [];
  final List<CompletedTask> _completedTasks = [];

  UnmodifiableListView<MustDoTask> get tasks {
    _removeExpiredCompletedTasks();
    return UnmodifiableListView(_tasks);
  }

  UnmodifiableListView<CompletedTask> get completedTasks {
    _removeExpiredCompletedTasks();
    return UnmodifiableListView(_completedTasks);
  }

  void addTask(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _tasks.add(MustDoTask(title: trimmed));
    notifyListeners();
  }

  void toggleTask(MustDoTask task, bool? value) {
    if (value ?? false) {
      _completedTasks.insert(
        0,
        CompletedTask(title: task.title, completedAt: DateTime.now()),
      );
      _tasks.remove(task);
      _removeExpiredCompletedTasks();
      notifyListeners();
      return;
    }

    task.isDone = false;
    notifyListeners();
  }

  void deleteCompletedTask(CompletedTask task) {
    _completedTasks.remove(task);
    notifyListeners();
  }

  void _removeExpiredCompletedTasks() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    _completedTasks.removeWhere((task) => task.completedAt.isBefore(cutoff));
  }
}

class MustDoTask {
  MustDoTask({
    required this.title,
    this.isDone = false,
  });

  final String title;
  bool isDone;
}

class CompletedTask {
  CompletedTask({
    required this.title,
    required this.completedAt,
  });

  final String title;
  final DateTime completedAt;
}
