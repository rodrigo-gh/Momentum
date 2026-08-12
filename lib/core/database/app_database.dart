import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class TaskRecords extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get scheduledDate => dateTime().nullable()();
  IntColumn get scheduledTimeMinutes => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get priorityPosition => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DaySummaryRecords extends Table {
  DateTimeColumn get date => dateTime()();
  IntColumn get completedPriorities => integer()();
  IntColumn get plannedPriorities => integer()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

@DriftDatabase(tables: [TaskRecords, DaySummaryRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'momentum'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  Stream<List<TaskRecord>> watchTasks() {
    final query = select(taskRecords)
      ..orderBy([
        (row) => OrderingTerm.desc(row.scheduledDate),
        (row) => OrderingTerm.desc(row.updatedAt),
      ]);
    return query.watch();
  }

  Future<TaskRecord?> getTask(String id) {
    return (select(
      taskRecords,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
  }

  Future<void> saveTask(TaskRecordsCompanion task) {
    return into(taskRecords).insertOnConflictUpdate(task);
  }

  Future<void> deleteTask(String id) {
    return (delete(taskRecords)..where((row) => row.id.equals(id))).go();
  }

  Stream<List<DaySummaryRecord>> watchRecentSummaries({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final query = select(daySummaryRecords)
      ..where((row) => row.date.isBiggerOrEqualValue(cutoff))
      ..orderBy([(row) => OrderingTerm.desc(row.date)]);
    return query.watch();
  }

  Future<void> saveSummary(DaySummaryRecordsCompanion summary) {
    return into(daySummaryRecords).insertOnConflictUpdate(summary);
  }

  Future<void> deleteEverything() => transaction(() async {
    await delete(taskRecords).go();
    await delete(daySummaryRecords).go();
  });
}
