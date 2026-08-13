import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/core/time/date_utils.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';

Future<void> showTaskEditor(
  BuildContext context, {
  TaskItem? task,
  bool addToPriorities = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        TaskEditorSheet(task: task, initiallyPriority: addToPriorities),
  );
}

class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({super.key, this.task, this.initiallyPriority = false});

  final TaskItem? task;
  final bool initiallyPriority;

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime? _date;
  late TimeOfDay? _time;
  late bool _isPriority;
  var _showNotes = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title);
    _notesController = TextEditingController(text: task?.notes);
    _date = task?.scheduledDate ?? DateTime.now();
    final minutes = task?.scheduledTimeMinutes;
    _time = minutes == null
        ? null
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    _isPriority = task?.priorityPosition != null || widget.initiallyPriority;
    _showNotes = task?.notes?.isNotEmpty ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider).valueOrNull ?? const <TaskItem>[];
    final todayPriorities = tasks
        .where(
          (item) =>
              item.id != widget.task?.id &&
              item.priorityPosition != null &&
              isSameDay(item.scheduledDate, DateTime.now()),
        )
        .toList();
    final priorityFull = todayPriorities.length >= 3;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.task == null ? 'Nova tarefa' : 'Editar tarefa',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                maxLength: 160,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'O que você quer fazer?',
                  counterText: '',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Escreva um título para a tarefa.'
                    : null,
                onFieldSubmitted: (_) => _save(todayPriorities),
              ),
              const SizedBox(height: 12),
              if (_showNotes)
                TextFormField(
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 600,
                  decoration: const InputDecoration(labelText: 'Notas'),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showNotes = true),
                    icon: const Icon(Icons.notes_rounded),
                    label: const Text('Adicionar notas'),
                  ),
                ),
              const SizedBox(height: 8),
              _DateSelector(
                date: _date,
                onChanged: (value) => setState(() {
                  _date = value;
                  if (value == null || !isSameDay(value, DateTime.now())) {
                    _isPriority = false;
                  }
                }),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: _time ?? TimeOfDay.now(),
                  );
                  if (selected != null) setState(() => _time = selected);
                },
                icon: const Icon(Icons.schedule_rounded),
                label: Text(
                  _time == null
                      ? 'Adicionar horário'
                      : 'Horário: ${_time!.format(context)}',
                ),
              ),
              if (_time != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => _time = null),
                    child: const Text('Remover horário'),
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Adicionar às prioridades de hoje'),
                subtitle: priorityFull && !_isPriority
                    ? const Text('Os três espaços de hoje já estão ocupados.')
                    : const Text('Você pode escolher até três.'),
                value: _isPriority,
                onChanged: priorityFull && !_isPriority
                    ? null
                    : (value) => setState(() {
                        _isPriority = value;
                        if (value) _date = DateTime.now();
                      }),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : () => _save(todayPriorities),
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(widget.task == null ? 'Criar tarefa' : 'Salvar'),
              ),
              if (widget.task != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: _saving ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Excluir tarefa'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save(List<TaskItem> otherPriorities) async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final used = otherPriorities
        .map((task) => task.priorityPosition)
        .whereType<int>()
        .toSet();
    final firstFree = [
      1,
      2,
      3,
    ].firstWhere((position) => !used.contains(position), orElse: () => 3);
    final timeMinutes = _time == null ? null : _time!.hour * 60 + _time!.minute;
    try {
      final actions = ref.read(taskActionsProvider);
      final task = widget.task;
      if (task == null) {
        await actions.create(
          title: _titleController.text,
          notes: _notesController.text,
          scheduledDate: _date,
          scheduledTimeMinutes: timeMinutes,
          priorityPosition: _isPriority ? firstFree : null,
        );
      } else {
        await actions.update(
          task,
          title: _titleController.text,
          notes: _notesController.text,
          scheduledDate: _date,
          scheduledTimeMinutes: timeMinutes,
          priorityPosition: _isPriority
              ? task.priorityPosition ?? firstFree
              : null,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir esta tarefa?'),
        content: const Text('Esta ação remove a tarefa deste aparelho.'),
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
    if (confirmed != true || !mounted) return;
    await ref.read(taskActionsProvider).delete(widget.task!);
    if (mounted) Navigator.of(context).pop();
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.date, required this.onChanged});

  final DateTime? date;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final custom =
        date != null && !isSameDay(date, today) && !isSameDay(date, tomorrow);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Hoje'),
          selected: isSameDay(date, today),
          onSelected: (_) => onChanged(today),
        ),
        ChoiceChip(
          label: const Text('Amanhã'),
          selected: isSameDay(date, tomorrow),
          onSelected: (_) => onChanged(tomorrow),
        ),
        ChoiceChip(
          label: const Text('Sem data'),
          selected: date == null,
          onSelected: (_) => onChanged(null),
        ),
        ActionChip(
          avatar: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(
            custom
                ? '${date!.day.toString().padLeft(2, '0')}/${date!.month.toString().padLeft(2, '0')}'
                : 'Outra data',
          ),
          onPressed: () async {
            final selected = await showDatePicker(
              context: context,
              firstDate: DateTime(today.year - 1),
              lastDate: DateTime(today.year + 5),
              initialDate: date ?? today,
            );
            if (selected != null) onChanged(selected);
          },
        ),
      ],
    );
  }
}
