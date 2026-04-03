import 'dart:async';
import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class TaskBoardController extends ChangeNotifier {
  TaskBoardController({String? userId, FirebaseFirestore? firestore})
      : _userId = userId,
        _firestore = firestore {
    _startListeningIfNeeded();
  }

  final String? _userId;
  final FirebaseFirestore? _firestore;
  final List<MustDoTask> _tasks = [];
  final List<CompletedTask> _completedTasks = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _tasksSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _completedTasksSubscription;

  UnmodifiableListView<MustDoTask> get tasks => UnmodifiableListView(_tasks);

  UnmodifiableListView<CompletedTask> get completedTasks =>
      UnmodifiableListView(_completedTasks);

  Future<void> addTask(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    if (_userId == null) {
      _tasks.add(MustDoTask(id: _localId(), title: trimmed));
      notifyListeners();
      return;
    }

    await _tasksCollection.add({
      'title': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleTask(MustDoTask task, bool? value) async {
    if (!(value ?? false)) {
      return;
    }

    if (_userId == null) {
      _completedTasks.insert(
        0,
        CompletedTask(
          id: task.id,
          title: task.title,
          completedAt: DateTime.now(),
        ),
      );
      _tasks.removeWhere((item) => item.id == task.id);
      _removeExpiredCompletedTasks();
      notifyListeners();
      return;
    }

    await _completedTasksCollection.add({
      'title': task.title,
      'completedAt': FieldValue.serverTimestamp(),
    });
    await _tasksCollection.doc(task.id).delete();
    await _removeExpiredCompletedTasksFromFirestore();
  }

  Future<void> deleteCompletedTask(CompletedTask task) async {
    if (_userId == null) {
      _completedTasks.removeWhere((item) => item.id == task.id);
      notifyListeners();
      return;
    }

    await _completedTasksCollection.doc(task.id).delete();
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    _completedTasksSubscription?.cancel();
    super.dispose();
  }

  void _startListeningIfNeeded() {
    if (_userId == null) {
      return;
    }

    final firestore = _firestore ?? FirebaseFirestore.instance;

    _tasksSubscription = firestore
        .collection('users')
        .doc(_userId)
        .collection('tasks')
        .orderBy('createdAt')
        .snapshots()
        .listen((snapshot) {
      _tasks
        ..clear()
        ..addAll(
          snapshot.docs.map(
            (doc) => MustDoTask(
              id: doc.id,
              title: (doc.data()['title'] as String?) ?? '',
            ),
          ),
        );
      notifyListeners();
    });

    _completedTasksSubscription = firestore
        .collection('users')
        .doc(_userId)
        .collection('completed_tasks')
        .orderBy('completedAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _completedTasks
        ..clear()
        ..addAll(
          snapshot.docs.map((doc) {
            final data = doc.data();
            final completedAt = data['completedAt'];
            return CompletedTask(
              id: doc.id,
              title: (data['title'] as String?) ?? '',
              completedAt: completedAt is Timestamp
                  ? completedAt.toDate()
                  : DateTime.now(),
            );
          }),
        );
      _removeExpiredCompletedTasks();
      notifyListeners();
    });
  }

  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      _resolvedFirestore
          .collection('users')
          .doc(_userId)
          .collection('tasks');

  CollectionReference<Map<String, dynamic>> get _completedTasksCollection =>
      _resolvedFirestore
          .collection('users')
          .doc(_userId)
          .collection('completed_tasks');

  FirebaseFirestore get _resolvedFirestore =>
      _firestore ?? FirebaseFirestore.instance;

  Future<void> _removeExpiredCompletedTasksFromFirestore() async {
    if (_userId == null) {
      return;
    }

    final cutoff = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(days: 7)),
    );
    final expired = await _completedTasksCollection
        .where('completedAt', isLessThan: cutoff)
        .get();

    for (final doc in expired.docs) {
      await doc.reference.delete();
    }
  }

  void _removeExpiredCompletedTasks() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    _completedTasks.removeWhere((task) => task.completedAt.isBefore(cutoff));
  }

  String _localId() => DateTime.now().microsecondsSinceEpoch.toString();
}

class MustDoTask {
  MustDoTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  bool isDone;
}

class CompletedTask {
  CompletedTask({
    required this.id,
    required this.title,
    required this.completedAt,
  });

  final String id;
  final String title;
  final DateTime completedAt;
}
