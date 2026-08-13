import 'package:drift/drift.dart';
import 'package:momentum/core/database/app_database.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/domain/task_repository.dart';

final class LocalTaskRepository implements TaskRepository {
  const LocalTaskRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> delete(String id) => _database.deleteTask(id);

  @override
  Future<void> deleteAll() async => _database.deleteEverything();

  @override
  Future<TaskItem?> getById(String id) async {
    final record = await _database.getTask(id);
    return record == null ? null : _fromRecord(record);
  }

  @override
  Future<TaskItem> save(TaskItem task) async {
    await _database.saveTask(
      TaskRecordsCompanion(
        id: Value(task.id),
        title: Value(task.title),
        notes: Value(task.notes),
        scheduledDate: Value(task.scheduledDate),
        scheduledTimeMinutes: Value(task.scheduledTimeMinutes),
        status: Value(task.status.name),
        completedAt: Value(task.completedAt),
        createdAt: Value(task.createdAt),
        updatedAt: Value(task.updatedAt),
        priorityPosition: Value(task.priorityPosition),
        version: Value(task.version),
        pendingSync: Value(task.isPendingSync),
      ),
    );
    return task;
  }

  @override
  Stream<List<TaskItem>> watchAll() {
    return _database.watchTasks().map(
      (records) => records.map(_fromRecord).toList(growable: false),
    );
  }

  TaskItem _fromRecord(TaskRecord record) {
    return TaskItem(
      id: record.id,
      title: record.title,
      notes: record.notes,
      scheduledDate: record.scheduledDate,
      scheduledTimeMinutes: record.scheduledTimeMinutes,
      status: TaskStatus.values.byName(record.status),
      completedAt: record.completedAt,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
      priorityPosition: record.priorityPosition,
      version: record.version,
      isPendingSync: record.pendingSync,
    );
  }
}
