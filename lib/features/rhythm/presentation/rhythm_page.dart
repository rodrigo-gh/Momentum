import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/core/widgets/momentum_widgets.dart';
import 'package:momentum/features/planning/domain/day_summary.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';

class RhythmPage extends ConsumerWidget {
  const RhythmPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaries = ref.watch(daySummariesProvider);
    final tasks = ref.watch(tasksProvider);
    return MomentumPage(
      child: Column(
        children: [
          const MomentumHeader(
            title: 'Ritmo',
            subtitle: 'Consistência sem cobrança.',
          ),
          Expanded(
            child: summaries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const MomentumEmptyState(
                icon: Icons.insights_outlined,
                title: 'Seu ritmo está sendo preparado',
                message: 'Tente novamente em instantes.',
              ),
              data: (history) => tasks.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) =>
                    _RhythmContent(history: history, tasks: const []),
                data: (items) => _RhythmContent(history: history, tasks: items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmContent extends StatelessWidget {
  const _RhythmContent({required this.history, required this.tasks});

  final List<DaySummary> history;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final weekStart = startOfWeek(today);
    final weekDays = List.generate(
      7,
      (index) => weekStart.add(Duration(days: index)),
    );
    final intentional = <DateTime>{
      for (final summary in history)
        if (summary.isIntentional) dateOnly(summary.date),
      for (final task in tasks)
        if (task.completedAt != null) dateOnly(task.completedAt!),
    };
    final appeared = weekDays.where(intentional.contains).length;
    final weekCompleted = tasks
        .where(
          (task) =>
              task.completedAt != null &&
              !dateOnly(task.completedAt!).isBefore(weekStart) &&
              task.priorityPosition != null,
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appeared == 0
                      ? 'Seu ritmo começa com um único dia.'
                      : 'Você apareceu em $appeared de 7 dias.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in weekDays)
                      _DayDot(
                        day: day,
                        intentional: intentional.contains(day),
                        isToday: isSameDay(day, today),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '$weekCompleted prioridades concluídas nesta semana',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader('Dias encerrados'),
        const SizedBox(height: 10),
        if (history.isEmpty)
          const MomentumEmptyState(
            icon: Icons.spa_outlined,
            title: 'Seu ritmo começa aqui',
            message: 'Ao encerrar um dia, o resumo aparecerá neste espaço.',
          )
        else
          for (final summary in history) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${summary.date.day}')),
                title: Text(
                  DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(summary.date),
                ),
                subtitle: Text(
                  '${summary.completedPriorities} de ${summary.plannedPriorities} prioridades concluídas',
                ),
                trailing: Icon(
                  summary.completedPriorities > 0
                      ? Icons.check_circle_rounded
                      : Icons.wb_twilight_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.intentional,
    required this.isToday,
  });

  final DateTime day;
  final bool intentional;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label:
          '${DateFormat.EEEE('pt_BR').format(day)}, ${intentional ? 'dia intencional' : 'sem registro'}',
      child: Column(
        children: [
          Text(
            DateFormat.E('pt_BR').format(day).substring(0, 1).toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: intentional ? colors.primary : colors.surfaceContainerHigh,
              border: isToday
                  ? Border.all(color: colors.secondary, width: 2)
                  : null,
            ),
            child: intentional
                ? Icon(Icons.check_rounded, size: 18, color: colors.onPrimary)
                : Text('${day.day}'),
          ),
        ],
      ),
    );
  }
}
