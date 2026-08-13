import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:momentum/app/providers.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final user = ref.watch(authStateProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: settings.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Não foi possível abrir as configurações.'),
              ),
              data: (value) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline_rounded),
                      ),
                      title: Text(user?.displayName ?? 'Você'),
                      subtitle: const Text('Perfil local neste aparelho'),
                    ),
                  ),
                  const _SettingsLabel('Aparência'),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.palette_outlined),
                          title: const Text('Tema'),
                          trailing: DropdownButton<ThemeMode>(
                            value: value.themeMode,
                            underline: const SizedBox.shrink(),
                            items: const [
                              DropdownMenuItem(
                                value: ThemeMode.system,
                                child: Text('Sistema'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.light,
                                child: Text('Claro'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.dark,
                                child: Text('Escuro'),
                              ),
                            ],
                            onChanged: (theme) {
                              if (theme != null) {
                                ref
                                    .read(settingsControllerProvider.notifier)
                                    .save(
                                      (current) =>
                                          current.copyWith(themeMode: theme),
                                    );
                              }
                            },
                          ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(
                            Icons.motion_photos_off_outlined,
                          ),
                          title: const Text('Reduzir animações'),
                          subtitle: const Text(
                            'Troca movimentos por transições mais discretas.',
                          ),
                          value: value.reduceMotion,
                          onChanged: (enabled) => ref
                              .read(settingsControllerProvider.notifier)
                              .save(
                                (current) =>
                                    current.copyWith(reduceMotion: enabled),
                              ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(Icons.vibration_rounded),
                          title: const Text('Resposta tátil'),
                          value: value.hapticsEnabled,
                          onChanged: (enabled) => ref
                              .read(settingsControllerProvider.notifier)
                              .save(
                                (current) =>
                                    current.copyWith(hapticsEnabled: enabled),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const _SettingsLabel('Planejamento'),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.nights_stay_outlined),
                      title: const Text('Sugerir encerramento'),
                      subtitle: Text('A partir das ${value.dayReviewHour}h'),
                      trailing: DropdownButton<int>(
                        value: value.dayReviewHour,
                        underline: const SizedBox.shrink(),
                        items: [18, 19, 20, 21, 22]
                            .map(
                              (hour) => DropdownMenuItem(
                                value: hour,
                                child: Text('${hour}h'),
                              ),
                            )
                            .toList(),
                        onChanged: (hour) {
                          if (hour != null) {
                            ref
                                .read(settingsControllerProvider.notifier)
                                .save(
                                  (current) =>
                                      current.copyWith(dayReviewHour: hour),
                                );
                          }
                        },
                      ),
                    ),
                  ),
                  const _SettingsLabel('Dados e conta'),
                  Card(
                    child: Column(
                      children: [
                        const ListTile(
                          leading: Icon(Icons.cloud_off_outlined),
                          title: Text('Sincronização em nuvem'),
                          subtitle: Text(
                            'Será ativada quando a API pública estiver disponível.',
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.logout_rounded),
                          title: const Text('Sair deste aparelho'),
                          onTap: () => _signOut(context, ref),
                        ),
                        ListTile(
                          textColor: Theme.of(context).colorScheme.error,
                          iconColor: Theme.of(context).colorScheme.error,
                          leading: const Icon(Icons.delete_forever_outlined),
                          title: const Text('Excluir conta e dados locais'),
                          onTap: () => _deleteAccount(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) => Text(
                      snapshot.hasData
                          ? 'Momentum ${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                          : 'Momentum',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await _confirm(
      context,
      title: 'Sair deste aparelho?',
      message:
          'Como a conta ainda é local, as tarefas serão removidas para proteger seus dados.',
      action: 'Sair',
    );
    if (!confirmed) return;
    await ref.read(taskRepositoryProvider).deleteAll();
    await ref.read(settingsControllerProvider.notifier).reset();
    await ref.read(authRepositoryProvider).signOut();
    if (context.mounted) context.go('/welcome');
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await _confirm(
      context,
      title: 'Excluir tudo definitivamente?',
      message:
          'Todas as tarefas, preferências e o perfil local serão removidos deste aparelho.',
      action: 'Excluir tudo',
    );
    if (!confirmed) return;
    await ref.read(taskRepositoryProvider).deleteAll();
    await ref.read(settingsControllerProvider.notifier).reset();
    await ref.read(authRepositoryProvider).deleteAccount();
    if (context.mounted) context.go('/welcome');
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 8),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
