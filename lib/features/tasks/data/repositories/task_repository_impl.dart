import 'dart:math' as math;

import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/shared/models/category_model.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class TaskRepositoryImpl {
  final math.Random _random;

  TaskRepositoryImpl({math.Random? random}) : _random = random ?? math.Random();

  String _generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(99999)}';

  List<TaskModel> getActiveTasks() {
    return DatabaseService.taskBox.values
        .where((task) => !task.isArchived)
        .toList();
  }

  List<CategoryModel> getCategories() {
    return DatabaseService.categoryBox.values.toList();
  }

  TaskModel? getTaskById(String id) {
    return DatabaseService.taskBox.get(id);
  }

  Future<void> createTask(TaskModel task) async {
    task
      ..id = _generateId()
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    await DatabaseService.taskBox.put(task.id, task);
  }

  Future<void> updateTask(TaskModel task) async {
    task.updatedAt = DateTime.now();
    await DatabaseService.taskBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await DatabaseService.taskBox.delete(id);
  }

  Future<void> toggleComplete(String id) async {
    final task = getTaskById(id);
    if (task == null) return;

    task
      ..isCompleted = !task.isCompleted
      ..completedAt = task.isCompleted ? DateTime.now() : null
      ..updatedAt = DateTime.now();

    await DatabaseService.taskBox.put(id, task);
  }
}
