import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momentum/app/providers.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Um dia com intenção, não uma lista infinita.',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 24),
                  const _OnboardingPoint(
                    icon: Icons.filter_3_rounded,
                    title: 'Três prioridades',
                    message:
                        'Escolha o que realmente merece sua atenção. O resto continua organizado.',
                  ),
                  const _OnboardingPoint(
                    icon: Icons.offline_bolt_outlined,
                    title: 'Funciona offline',
                    message:
                        'Tudo abre rápido e fica salvo no aparelho, mesmo sem conexão.',
                  ),
                  const _OnboardingPoint(
                    icon: Icons.wb_twilight_rounded,
                    title: 'Encerre sem culpa',
                    message:
                        'No fim do dia, reagende o restante e reconheça o que avançou.',
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.public_rounded),
                      title: const Text('Fuso horário do aparelho'),
                      subtitle: Text(DateTime.now().timeZoneName),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(settingsControllerProvider.notifier)
                        .save(
                          (settings) =>
                              settings.copyWith(hasCompletedOnboarding: true),
                        ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Escolher minhas prioridades'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPoint extends StatelessWidget {
  const _OnboardingPoint({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(child: Icon(icon)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
