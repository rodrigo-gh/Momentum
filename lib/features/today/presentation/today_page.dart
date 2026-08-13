import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/core/widgets/momentum_widgets.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/presentation/task_editor_sheet.dart';
import 'package:momentum/features/tasks/presentation/task_tile.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final user = ref.watch(authStateProvider).valueOrNull;
    final now = DateTime.now();
    return MomentumPage(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTaskEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova tarefa'),
      ),
      child: Column(
        children: [
          MomentumHeader(
            title: '${_greeting(now)}, ${user?.displayName ?? 'você'}',
            subtitle: DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(now),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LocalModeChip(),
                IconButton(
                  tooltip: 'Configurações',
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
          ),
          const OfflineBanner(),
          Expanded(
            child: tasks.when(
              loading: () => const _TodaySkeleton(),
              error: (error, stackTrace) => MomentumEmptyState(
                icon: Icons.sync_problem_rounded,
                title: 'Não foi possível abrir seu dia',
                message:
                    'Tente novamente. Seus dados locais continuam seguros.',
                action: FilledButton(
                  onPressed: () => ref.invalidate(tasksProvider),
                  child: const Text('Tentar novamente'),
                ),
              ),
              data: (items) => _TodayContent(items: items),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting(DateTime now) {
    if (now.hour < 12) return 'Bom dia';
    if (now.hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }
}

class _TodayContent extends ConsumerWidget {
  const _TodayContent({required this.items});

  final List<TaskItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateTime.now();
    final priorities =
        items
            .where(
              (task) =>
                  task.priorityPosition != null &&
                  isSameDay(task.scheduledDate, today),
            )
            .toList()
          ..sort((a, b) => a.priorityPosition!.compareTo(b.priorityPosition!));
    final otherToday = items
        .where(
          (task) =>
              task.priorityPosition == null &&
              task.status == TaskStatus.open &&
              isSameDay(task.scheduledDate, today),
        )
        .toList();
    final completed = priorities.where((task) => task.isCompleted).length;

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(tasksProvider),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
        children: [
          _DayProgress(completed: completed, total: priorities.length),
          const SizedBox(height: 28),
          const SectionHeader('Minhas prioridades'),
          const SizedBox(height: 12),
          for (var position = 1; position <= 3; position++) ...[
            if (_priorityFor(position, priorities) case final task?)
              _PriorityCard(
                task: task,
                position: position,
                canMoveUp: position > 1,
                canMoveDown: position < priorities.length,
                onMove: (offset) => _move(ref, priorities, task, offset),
              )
            else
              _EmptyPrioritySlot(
                position: position,
                onTap: () => _showPriorityPicker(context, ref, items, position),
              ),
            const SizedBox(height: 10),
          ],
          if (priorities.isEmpty && otherToday.isEmpty) ...[
            const SizedBox(height: 8),
            MomentumEmptyState(
              icon: Icons.air_rounded,
              title: 'Seu dia ainda está leve',
              message:
                  'Escolha até três coisas que realmente merecem sua atenção.',
              action: FilledButton.icon(
                onPressed: () => showTaskEditor(context, addToPriorities: true),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Escolher a primeira'),
              ),
            ),
          ],
          if (otherToday.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeader('Outras para hoje'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final task in otherToday)
                    TaskTile(
                      task: task,
                      compact: true,
                      onTap: () => showTaskEditor(context, task: task),
                    ),
                ],
              ),
            ),
          ],
          if (priorities.isNotEmpty || otherToday.isNotEmpty) ...[
            const SizedBox(height: 24),
            _DayReviewCard(
              completed: completed,
              planned: priorities.length,
              onTap: () => context.push('/day-review'),
            ),
          ],
        ],
      ),
    );
  }

  TaskItem? _priorityFor(int position, List<TaskItem> priorities) {
    for (final task in priorities) {
      if (task.priorityPosition == position) return task;
    }
    return null;
  }

  Future<void> _move(
    WidgetRef ref,
    List<TaskItem> priorities,
    TaskItem task,
    int offset,
  ) async {
    final from = priorities.indexOf(task);
    final to = from + offset;
    if (to < 0 || to >= priorities.length) return;
    final reordered = [...priorities];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    await ref.read(taskActionsProvider).reorderPriorities(reordered);
  }

  Future<void> _showPriorityPicker(
    BuildContext context,
    WidgetRef ref,
    List<TaskItem> allTasks,
    int position,
  ) async {
    final candidates = allTasks
        .where(
          (task) =>
              task.status == TaskStatus.open && task.priorityPosition == null,
        )
        .toList();
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Prioridade $position',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (candidates.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Você ainda não tem outras tarefas abertas.'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (_, index) {
                    final task = candidates[index];
                    return ListTile(
                      leading: const Icon(Icons.radio_button_unchecked_rounded),
                      title: Text(task.title),
                      onTap: () async {
                        await ref
                            .read(taskActionsProvider)
                            .setPriority(task, position);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(sheetContext);
                showTaskEditor(context, addToPriorities: true);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Criar nova tarefa'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: '$completed de 3 prioridades concluídas',
      child: Card(
        color: colors.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: completed / 3,
                      strokeWidth: 6,
                      color: colors.primary,
                      backgroundColor: colors.surface.withValues(alpha: 0.65),
                    ),
                    Text(
                      '$completed/3',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      completed == 3
                          ? 'O essencial está feito'
                          : total == 0
                          ? 'Escolha o que importa hoje'
                          : 'Um passo de cada vez',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      completed == 3
                          ? 'O restante pode esperar.'
                          : 'Seu dia não precisa caber numa lista infinita.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityCard extends ConsumerWidget {
  const _PriorityCard({
    required this.task,
    required this.position,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMove,
  });

  final TaskItem task;
  final int position;
  final bool canMoveUp;
  final bool canMoveDown;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
        child: Row(
          children: [
            Semantics(
              label: 'Prioridade $position',
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text('$position'),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: TaskTile(
                task: task,
                compact: true,
                onTap: () => showTaskEditor(context, task: task),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Mais ações para ${task.title}',
              onSelected: (value) async {
                switch (value) {
                  case 'up':
                    onMove(-1);
                    break;
                  case 'down':
                    onMove(1);
                    break;
                  case 'remove':
                    await ref.read(taskActionsProvider).setPriority(task, null);
                    break;
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'up',
                  enabled: canMoveUp,
                  child: const Text('Mover para cima'),
                ),
                PopupMenuItem(
                  value: 'down',
                  enabled: canMoveDown,
                  child: const Text('Mover para baixo'),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remover das prioridades'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPrioritySlot extends StatelessWidget {
  const _EmptyPrioritySlot({required this.position, required this.onTap});

  final int position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Escolher prioridade $position',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(radius: 16, child: Text('$position')),
              const SizedBox(width: 14),
              const Icon(Icons.add_circle_outline_rounded),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Escolher prioridade',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayReviewCard extends StatelessWidget {
  const _DayReviewCard({
    required this.completed,
    required this.planned,
    required this.onTap,
  });

  final int completed;
  final int planned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.nights_stay_outlined, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Encerrar meu dia',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('$completed de $planned prioridades concluídas'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => Container(
        height: index == 0 ? 90 : 68,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
