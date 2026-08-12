import 'package:flutter_test/flutter_test.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/domain/task_repository.dart';

void main() {
  group('TaskActions', () {
    late _MemoryTaskRepository repository;
    late TaskActions actions;

    setUp(() {
      repository = _MemoryTaskRepository();
      actions = TaskActions(repository);
    });

    test('creates a trimmed task scheduled as a daily priority', () async {
      final task = await actions.create(
        title: '  Preparar o dia  ',
        scheduledDate: DateTime(2026, 8, 12, 18),
        priorityPosition: 1,
      );

      expect(task.title, 'Preparar o dia');
      expect(task.scheduledDate, DateTime(2026, 8, 12));
      expect(task.priorityPosition, 1);
      expect(repository.items.single.id, task.id);
    });

    test('completes and reopens a task', () async {
      final task = await actions.create(title: 'Caminhar');
      final completed = await actions.toggleCompleted(task);
      final reopened = await actions.toggleCompleted(completed);

      expect(completed.status, TaskStatus.completed);
      expect(completed.completedAt, isNotNull);
      expect(reopened.status, TaskStatus.open);
      expect(reopened.completedAt, isNull);
    });

    test('moving a task away from today removes daily priority', () async {
      final task = await actions.create(
        title: 'Ler',
        scheduledDate: DateTime.now(),
        priorityPosition: 2,
      );
      final moved = await actions.schedule(
        task,
        DateTime.now().add(const Duration(days: 1)),
      );

      expect(moved.priorityPosition, isNull);
    });
  });
}

class _MemoryTaskRepository implements TaskRepository {
  final List<TaskItem> items = [];

  @override
  Future<void> delete(String id) async {
    items.removeWhere((task) => task.id == id);
  }

  @override
  Future<void> deleteAll() async => items.clear();

  @override
  Future<TaskItem?> getById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<TaskItem> save(TaskItem task) async {
    items.removeWhere((item) => item.id == task.id);
    items.add(task);
    return task;
  }

  @override
  Stream<List<TaskItem>> watchAll() => Stream.value(items);
}
