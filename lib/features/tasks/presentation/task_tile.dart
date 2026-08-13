import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/features/settings/domain/app_settings.dart';
import 'package:momentum/features/tasks/application/task_actions.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';

class TaskTile extends ConsumerWidget {
  const TaskTile({
    required this.task,
    super.key,
    this.onTap,
    this.compact = false,
    this.trailing,
  });

  final TaskItem task;
  final VoidCallback? onTap;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider).valueOrNull;
    return Semantics(
      button: true,
      label: task.isCompleted
          ? '${task.title}, concluída'
          : '${task.title}, aberta',
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 0 : 4,
        ),
        leading: Checkbox(
          value: task.isCompleted,
          semanticLabel: task.isCompleted
              ? 'Reabrir ${task.title}'
              : 'Concluir ${task.title}',
          onChanged: (_) async {
            if (settings?.hapticsEnabled ?? true) {
              await HapticFeedback.selectionClick();
            }
            await ref.read(taskActionsProvider).toggleCompleted(task);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    task.isCompleted ? 'Tarefa reaberta.' : 'Tarefa concluída.',
                  ),
                  action: SnackBarAction(
                    label: 'Desfazer',
                    onPressed: () => ref
                        .read(taskActionsProvider)
                        .toggleCompleted(
                          task.copyWith(
                            status: task.isCompleted
                                ? TaskStatus.open
                                : TaskStatus.completed,
                          ),
                        ),
                  ),
                ),
              );
          },
        ),
        title: AnimatedDefaultTextStyle(
          duration: Duration(
            milliseconds: _reduceMotion(context, settings) ? 80 : 180,
          ),
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : Theme.of(context).colorScheme.onSurface,
          ),
          child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        subtitle: _subtitle(context),
        trailing:
            trailing ??
            (task.isPendingSync
                ? const Tooltip(
                    message: 'Aguardando sincronização',
                    child: Icon(Icons.cloud_upload_outlined, size: 18),
                  )
                : null),
      ),
    );
  }

  Widget? _subtitle(BuildContext context) {
    final parts = <String>[];
    if (task.scheduledDate != null) {
      parts.add(DateFormat.MMMd('pt_BR').format(task.scheduledDate!));
    }
    if (task.scheduledTimeMinutes != null) {
      final hour = task.scheduledTimeMinutes! ~/ 60;
      final minute = task.scheduledTimeMinutes! % 60;
      parts.add(
        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
      );
    }
    if (parts.isEmpty) return null;
    return Text(parts.join(' · '));
  }

  bool _reduceMotion(BuildContext context, AppSettings? settings) {
    return MediaQuery.disableAnimationsOf(context) ||
        (settings?.reduceMotion ?? false);
  }
}
