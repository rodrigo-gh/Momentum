class DaySummary {
  const DaySummary({
    required this.date,
    required this.completedPriorities,
    required this.plannedPriorities,
    required this.closedAt,
  });

  final DateTime date;
  final int completedPriorities;
  final int plannedPriorities;
  final DateTime? closedAt;

  bool get isIntentional => closedAt != null || completedPriorities > 0;
}
