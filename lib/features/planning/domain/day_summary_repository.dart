import 'package:momentum/features/planning/domain/day_summary.dart';

abstract interface class DaySummaryRepository {
  Stream<List<DaySummary>> watchRecent({int days = 30});

  Future<void> closeDay(DaySummary summary);

  Future<void> deleteAll();
}
