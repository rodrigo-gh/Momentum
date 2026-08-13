import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/core/widgets/momentum_widgets.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/presentation/task_editor_sheet.dart';
import 'package:momentum/features/tasks/presentation/task_tile.dart';

enum _TaskFilter { open, completed, all }

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  final _searchController = TextEditingController();
  var _filter = _TaskFilter.open;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    return MomentumPage(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTaskEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova tarefa'),
      ),
      child: Column(
        children: [
          const MomentumHeader(
            title: 'Tarefas',
            subtitle: 'Tudo o que está no seu radar.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar tarefas',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        onPressed: () => setState(_searchController.clear),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<_TaskFilter>(
              segments: const [
                ButtonSegment(value: _TaskFilter.open, label: Text('Abertas')),
                ButtonSegment(
                  value: _TaskFilter.completed,
                  label: Text('Concluídas'),
                ),
                ButtonSegment(value: _TaskFilter.all, label: Text('Todas')),
              ],
              selected: {_filter},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  setState(() => _filter = selection.first),
            ),
          ),
          const SizedBox(height: 8),
          const OfflineBanner(),
          Expanded(
            child: tasks.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => MomentumEmptyState(
                icon: Icons.sync_problem_rounded,
                title: 'Não foi possível abrir as tarefas',
                message: 'Tente novamente em instantes.',
                action: FilledButton(
                  onPressed: () => ref.invalidate(tasksProvider),
                  child: const Text('Tentar novamente'),
                ),
              ),
              data: _buildTasks,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasks(List<TaskItem> allTasks) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = allTasks.where((task) {
      final matchesFilter = switch (_filter) {
        _TaskFilter.open => task.status == TaskStatus.open,
        _TaskFilter.completed => task.status == TaskStatus.completed,
        _TaskFilter.all => task.status != TaskStatus.archived,
      };
      final matchesQuery =
          query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          (task.notes?.toLowerCase().contains(query) ?? false);
      return matchesFilter && matchesQuery;
    }).toList();

    if (filtered.isEmpty) {
      return MomentumEmptyState(
        icon: query.isEmpty
            ? Icons.check_circle_outline_rounded
            : Icons.search_off,
        title: query.isEmpty
            ? 'Nada pendente por aqui'
            : 'Nenhuma tarefa combina com essa busca',
        message: query.isEmpty
            ? 'Quando algo surgir, anote sem deixar ocupar sua cabeça.'
            : 'Tente buscar com outras palavras.',
        action: query.isEmpty && _filter != _TaskFilter.completed
            ? FilledButton.icon(
                onPressed: () => showTaskEditor(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Criar tarefa'),
              )
            : null,
      );
    }

    final groups = _group(filtered);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
      children: [
        for (final group in groups.entries) ...[
          SectionHeader(group.key),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final task in group.value)
                  TaskTile(
                    task: task,
                    onTap: () => showTaskEditor(context, task: task),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Ações para ${task.title}',
                      onSelected: (value) => _handleAction(value, task),
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'today',
                          child: Text('Mover para hoje'),
                        ),
                        const PopupMenuItem(
                          value: 'tomorrow',
                          child: Text('Mover para amanhã'),
                        ),
                        const PopupMenuItem(
                          value: 'someday',
                          child: Text('Remover data'),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Excluir'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Map<String, List<TaskItem>> _group(List<TaskItem> tasks) {
    if (_filter == _TaskFilter.completed) return {'Concluídas': tasks};
    final today = DateTime.now();
    final groups = <String, List<TaskItem>>{};
    for (final task in tasks) {
      final date = task.scheduledDate;
      final label = task.isCompleted
          ? 'Concluídas'
          : date == null
          ? 'Sem data'
          : dateOnly(date).isBefore(dateOnly(today))
          ? 'Para retomar'
          : isSameDay(date, today)
          ? 'Hoje'
          : 'Próximas';
      groups.putIfAbsent(label, () => []).add(task);
    }
    const order = [
      'Para retomar',
      'Hoje',
      'Próximas',
      'Sem data',
      'Concluídas',
    ];
    return {
      for (final key in order)
        if (groups[key]?.isNotEmpty ?? false) key: groups[key]!,
    };
  }

  Future<void> _handleAction(String value, TaskItem task) async {
    final actions = ref.read(taskActionsProvider);
    switch (value) {
      case 'today':
        await actions.schedule(task, DateTime.now());
        break;
      case 'tomorrow':
        await actions.schedule(
          task,
          DateTime.now().add(const Duration(days: 1)),
        );
        break;
      case 'someday':
        await actions.schedule(task, null);
        break;
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Excluir esta tarefa?'),
            content: Text('“${task.title}” será removida deste aparelho.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
        if (confirmed == true) await actions.delete(task);
        break;
    }
  }
}
