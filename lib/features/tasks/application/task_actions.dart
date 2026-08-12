import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/analytics/product_analytics.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/domain/task_repository.dart';
import 'package:uuid/uuid.dart';

final taskActionsProvider = Provider<TaskActions>(
  (ref) => TaskActions(
    ref.watch(taskRepositoryProvider),
    ref.watch(productAnalyticsProvider),
  ),
);

class TaskActions {
  const TaskActions(
    this._repository, [
    this._analytics = const NoopProductAnalytics(),
  ]);

  final TaskRepository _repository;
  final ProductAnalytics _analytics;

  Future<TaskItem> create({
    required String title,
    String? notes,
    DateTime? scheduledDate,
    int? scheduledTimeMinutes,
    int? priorityPosition,
  }) async {
    final now = DateTime.now();
    final task = await _repository.save(
      TaskItem(
        id: const Uuid().v4(),
        title: title.trim(),
        notes: _clean(notes),
        scheduledDate: scheduledDate == null ? null : dateOnly(scheduledDate),
        scheduledTimeMinutes: scheduledTimeMinutes,
        priorityPosition: priorityPosition,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _analytics.track(
      'task_created',
      parameters: {'scheduled': scheduledDate != null},
    );
    return task;
  }

  Future<TaskItem> update(
    TaskItem task, {
    required String title,
    String? notes,
    DateTime? scheduledDate,
    int? scheduledTimeMinutes,
    int? priorityPosition,
  }) {
    return _repository.save(
      task.copyWith(
        title: title.trim(),
        notes: _clean(notes),
        clearNotes: _clean(notes) == null,
        scheduledDate: scheduledDate == null ? null : dateOnly(scheduledDate),
        clearScheduledDate: scheduledDate == null,
        scheduledTimeMinutes: scheduledTimeMinutes,
        clearScheduledTime: scheduledTimeMinutes == null,
        priorityPosition: priorityPosition,
        clearPriority: priorityPosition == null,
        updatedAt: DateTime.now(),
        version: task.version + 1,
      ),
    );
  }

  Future<TaskItem> toggleCompleted(TaskItem task) async {
    final completed = !task.isCompleted;
    final saved = await _repository.save(
      task.copyWith(
        status: completed ? TaskStatus.completed : TaskStatus.open,
        completedAt: completed ? DateTime.now() : null,
        clearCompletedAt: !completed,
        updatedAt: DateTime.now(),
        version: task.version + 1,
      ),
    );
    await _analytics.track(completed ? 'task_completed' : 'task_reopened');
    return saved;
  }

  Future<TaskItem> schedule(TaskItem task, DateTime? date) {
    return _repository.save(
      task.copyWith(
        scheduledDate: date == null ? null : dateOnly(date),
        clearScheduledDate: date == null,
        clearPriority: date == null || !isSameDay(date, DateTime.now()),
        updatedAt: DateTime.now(),
        version: task.version + 1,
      ),
    );
  }

  Future<TaskItem> setPriority(TaskItem task, int? position) {
    return _repository.save(
      task.copyWith(
        scheduledDate: position == null ? task.scheduledDate : DateTime.now(),
        priorityPosition: position,
        clearPriority: position == null,
        updatedAt: DateTime.now(),
        version: task.version + 1,
      ),
    );
  }

  Future<void> reorderPriorities(List<TaskItem> ordered) async {
    for (var index = 0; index < ordered.length; index++) {
      await setPriority(ordered[index], index + 1);
    }
  }

  Future<void> delete(TaskItem task) => _repository.delete(task.id);

  String? _clean(String? value) {
    final cleaned = value?.trim();
    return cleaned == null || cleaned.isEmpty ? null : cleaned;
  }
}
