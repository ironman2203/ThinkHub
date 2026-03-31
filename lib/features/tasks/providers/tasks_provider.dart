import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/task.dart';

class TasksProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _useFirestore = true;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Task> getTasksByGroup(String groupId) {
    return _tasks.where((task) => task.groupId == groupId).toList();
  }

  List<Task> getTasksByStatus(String groupId, TaskStatus status) {
    return _tasks
        .where((task) => task.groupId == groupId && task.status == status)
        .toList();
  }

  List<Task> getTasksDueToday() {
    final now = DateTime.now();
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.year == now.year &&
          task.dueDate!.month == now.month &&
          task.dueDate!.day == now.day;
    }).toList();
  }

  Future<void> loadTasks(String groupId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_useFirestore) {
        print('Loading tasks from Firestore for group: $groupId');
        final snapshot = await _firestore
            .collection('tasks')
            .where('groupId', isEqualTo: groupId)
            .orderBy('createdAt', descending: true)
            .get();

        _tasks = snapshot.docs.map((doc) {
          return Task.fromJson({
            'id': doc.id,
            ...doc.data(),
          });
        }).toList();

        print('Loaded ${_tasks.length} tasks from Firestore');
      } else {
        print('Using dummy tasks (Firestore unavailable)');
        await Future.delayed(const Duration(milliseconds: 500));
        _tasks = _getDummyTasks(groupId);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading tasks: $e');
      if (e.toString().toLowerCase().contains('database') ||
          e.toString().toLowerCase().contains('unavailable')) {
        _errorMessage = 'Using offline mode.';
        _useFirestore = false;
        _tasks = _getDummyTasks(groupId);
      } else {
        _errorMessage = e.toString();
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTask(Task task) async {
    try {
      if (_useFirestore) {
        print('Creating task in Firestore...');
        final docRef = await _firestore.collection('tasks').add(task.toJson());
        await docRef.update({'id': docRef.id});
        print('Task created with ID: ${docRef.id}');
        await loadTasks(task.groupId); // Reload tasks
      } else {
        print('Cannot create task - Firestore unavailable');
        _errorMessage = 'Cannot create tasks in offline mode';
        notifyListeners();
      }
    } catch (e) {
      print('Error creating task: $e');
      _errorMessage = 'Failed to create task: $e';
      notifyListeners();
    }
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus) async {
    try {
      if (_useFirestore) {
        print('Updating task status in Firestore...');
        await _firestore.collection('tasks').doc(taskId).update({
          'status': newStatus.toString().split('.').last,
          'completedAt': newStatus == TaskStatus.done
              ? DateTime.now().toIso8601String()
              : null,
        });
        print('Task status updated');
      }

      // Update local cache
      final index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        _tasks[index] = Task(
          id: _tasks[index].id,
          groupId: _tasks[index].groupId,
          title: _tasks[index].title,
          description: _tasks[index].description,
          status: newStatus,
          priority: _tasks[index].priority,
          assignedTo: _tasks[index].assignedTo,
          assignedToName: _tasks[index].assignedToName,
          dueDate: _tasks[index].dueDate,
          createdAt: _tasks[index].createdAt,
          completedAt: newStatus == TaskStatus.done ? DateTime.now() : null,
          comments: _tasks[index].comments,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error updating task status: $e');
      _errorMessage = 'Failed to update task: $e';
      notifyListeners();
    }
  }

  List<Task> _getDummyTasks(String groupId) {
    return [
      Task(
        id: '1',
        groupId: groupId,
        title: 'Design database schema',
        description: 'Create ER diagram and define tables',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        assignedTo: '1',
        assignedToName: 'Arafat',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Task(
        id: '2',
        groupId: groupId,
        title: 'Implement user authentication',
        description: 'Setup Firebase Auth and login screens',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        assignedTo: '1',
        assignedToName: 'Arafat',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Task(
        id: '3',
        groupId: groupId,
        title: 'Create API endpoints',
        description: 'Build RESTful API for backend',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        assignedTo: '2',
        assignedToName: 'Sarah',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }
}
