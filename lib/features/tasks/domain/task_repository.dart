import 'package:momentum/features/tasks/domain/task_item.dart';

abstract interface class TaskRepository {
  Stream<List<TaskItem>> watchAll();

  Future<TaskItem?> getById(String id);

  Future<TaskItem> save(TaskItem task);

  Future<void> delete(String id);

  Future<void> deleteAll();
}
