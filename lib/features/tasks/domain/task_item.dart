enum TaskStatus { open, completed, archived }

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.scheduledDate,
    this.scheduledTimeMinutes,
    this.completedAt,
    this.status = TaskStatus.open,
    this.priorityPosition,
    this.version = 1,
    this.isPendingSync = false,
  });

  final String id;
  final String title;
  final String? notes;
  final DateTime? scheduledDate;
  final int? scheduledTimeMinutes;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TaskStatus status;
  final int? priorityPosition;
  final int version;
  final bool isPendingSync;

  bool get isCompleted => status == TaskStatus.completed;

  TaskItem copyWith({
    String? title,
    String? notes,
    bool clearNotes = false,
    DateTime? scheduledDate,
    bool clearScheduledDate = false,
    int? scheduledTimeMinutes,
    bool clearScheduledTime = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    DateTime? updatedAt,
    TaskStatus? status,
    int? priorityPosition,
    bool clearPriority = false,
    int? version,
    bool? isPendingSync,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      notes: clearNotes ? null : notes ?? this.notes,
      scheduledDate: clearScheduledDate
          ? null
          : scheduledDate ?? this.scheduledDate,
      scheduledTimeMinutes: clearScheduledTime
          ? null
          : scheduledTimeMinutes ?? this.scheduledTimeMinutes,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      priorityPosition: clearPriority
          ? null
          : priorityPosition ?? this.priorityPosition,
      version: version ?? this.version,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }
}
