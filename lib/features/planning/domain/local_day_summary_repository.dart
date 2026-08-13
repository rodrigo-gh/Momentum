import 'package:drift/drift.dart';
import 'package:momentum/core/database/app_database.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/features/planning/domain/day_summary.dart';
import 'package:momentum/features/planning/domain/day_summary_repository.dart';

final class LocalDaySummaryRepository implements DaySummaryRepository {
  const LocalDaySummaryRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> closeDay(DaySummary summary) {
    return _database.saveSummary(
      DaySummaryRecordsCompanion(
        date: Value(dateOnly(summary.date)),
        completedPriorities: Value(summary.completedPriorities),
        plannedPriorities: Value(summary.plannedPriorities),
        closedAt: Value(summary.closedAt),
      ),
    );
  }

  @override
  Future<void> deleteAll() async => _database.deleteEverything();

  @override
  Stream<List<DaySummary>> watchRecent({int days = 30}) {
    return _database
        .watchRecentSummaries(days: days)
        .map(
          (records) => records
              .map(
                (record) => DaySummary(
                  date: record.date,
                  completedPriorities: record.completedPriorities,
                  plannedPriorities: record.plannedPriorities,
                  closedAt: record.closedAt,
                ),
              )
              .toList(growable: false),
        );
  }
}
