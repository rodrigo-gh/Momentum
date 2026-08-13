import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/features/planning/domain/day_summary.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';

enum _ReviewDecision { tomorrow, someday, complete }

class DayReviewPage extends ConsumerStatefulWidget {
  const DayReviewPage({super.key});

  @override
  ConsumerState<DayReviewPage> createState() => _DayReviewPageState();
}

class _DayReviewPageState extends ConsumerState<DayReviewPage> {
  final Map<String, _ReviewDecision> _decisions = {};
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Encerrar o dia')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: tasks.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Não foi possível preparar o encerramento.'),
              ),
              data: _buildContent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<TaskItem> allTasks) {
    final today = DateTime.now();
    final todayTasks = allTasks
        .where((task) => isSameDay(task.scheduledDate, today))
        .toList();
    final priorities = todayTasks
        .where((task) => task.priorityPosition != null)
        .toList();
    final pending = todayTasks
        .where((task) => task.status == TaskStatus.open)
        .toList();
    final completed = priorities.where((task) => task.isCompleted).length;
    final allDecided = pending.every(_hasDecision);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Icon(
                completed == priorities.length && priorities.isNotEmpty
                    ? Icons.auto_awesome_rounded
                    : Icons.nights_stay_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                completed == priorities.length && priorities.isNotEmpty
                    ? 'O essencial está feito.'
                    : 'Vamos abrir espaço para amanhã.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '$completed de ${priorities.length} prioridades concluídas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              if (pending.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Não há pendências para organizar.',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'O que fazer com o restante?',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        for (final task in pending) {
                          _decisions[task.id] = _ReviewDecision.tomorrow;
                        }
                      }),
                      child: const Text('Tudo para amanhã'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final task in pending) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            task.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<_ReviewDecision>(
                            initialValue: _decisions[task.id],
                            decoration: const InputDecoration(
                              labelText: 'Escolha um destino',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: _ReviewDecision.tomorrow,
                                child: Text('Mover para amanhã'),
                              ),
                              DropdownMenuItem(
                                value: _ReviewDecision.someday,
                                child: Text('Voltar para sem data'),
                              ),
                              DropdownMenuItem(
                                value: _ReviewDecision.complete,
                                child: Text('Marcar como concluída'),
                              ),
                            ],
                            onChanged: (value) => setState(() {
                              if (value != null) _decisions[task.id] = value;
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: FilledButton.icon(
            onPressed: !allDecided || _saving
                ? null
                : () => _finish(pending, priorities),
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.dark_mode_outlined),
            label: const Text('Encerrar meu dia'),
          ),
        ),
      ],
    );
  }

  bool _hasDecision(TaskItem task) => _decisions.containsKey(task.id);

  Future<void> _finish(
    List<TaskItem> pending,
    List<TaskItem> priorities,
  ) async {
    setState(() => _saving = true);
    final actions = ref.read(taskActionsProvider);
    for (final task in pending) {
      switch (_decisions[task.id]!) {
        case _ReviewDecision.tomorrow:
          await actions.schedule(
            task,
            DateTime.now().add(const Duration(days: 1)),
          );
          break;
        case _ReviewDecision.someday:
          await actions.schedule(task, null);
          break;
        case _ReviewDecision.complete:
          await actions.toggleCompleted(task);
          break;
      }
    }
    final completed =
        priorities.where((task) => task.isCompleted).length +
        pending
            .where(
              (task) =>
                  task.priorityPosition != null &&
                  _decisions[task.id] == _ReviewDecision.complete,
            )
            .length;
    await ref
        .read(daySummaryRepositoryProvider)
        .closeDay(
          DaySummary(
            date: DateTime.now(),
            completedPriorities: completed,
            plannedPriorities: priorities.length,
            closedAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.wb_twilight_rounded, size: 40),
        title: const Text('Dia encerrado'),
        content: Text(
          completed == 0
              ? 'Hoje você abriu espaço para amanhã.'
              : 'Você concluiu $completed de ${priorities.length} prioridades. Bom trabalho.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
    if (mounted) context.pop();
  }
}
