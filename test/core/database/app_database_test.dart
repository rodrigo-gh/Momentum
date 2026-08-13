import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momentum/core/database/app_database.dart';
import 'package:momentum/features/tasks/data/local_task_repository.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';

void main() {
  late AppDatabase database;
  late LocalTaskRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = LocalTaskRepository(database);
  });

  tearDown(() => database.close());

  test('persists and watches tasks through the domain repository', () async {
    final now = DateTime(2026, 8, 12, 10);
    final task = TaskItem(
      id: 'task-1',
      title: 'Preparar arquitetura',
      scheduledDate: DateTime(2026, 8, 12),
      createdAt: now,
      updatedAt: now,
      priorityPosition: 1,
    );

    await repository.save(task);
    final tasks = await repository.watchAll().first;

    expect(tasks, hasLength(1));
    expect(tasks.single.title, task.title);
    expect(tasks.single.priorityPosition, 1);
  });

  test('deleting everything clears tasks and day summaries', () async {
    final now = DateTime(2026, 8, 12, 10);
    await repository.save(
      TaskItem(
        id: 'task-1',
        title: 'Tarefa local',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await database.saveSummary(
      DaySummaryRecordsCompanion(
        date: Value(DateTime(2026, 8, 12)),
        completedPriorities: const Value(1),
        plannedPriorities: const Value(3),
        closedAt: Value(now),
      ),
    );

    await repository.deleteAll();

    expect(await database.select(database.taskRecords).get(), isEmpty);
    expect(await database.select(database.daySummaryRecords).get(), isEmpty);
  });
}
