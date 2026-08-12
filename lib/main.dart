import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/app/router.dart';
import 'package:momentum/app/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  runApp(const ProviderScope(child: MomentumApp()));
}

class MomentumApp extends ConsumerWidget {
  const MomentumApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider).valueOrNull;
    return MaterialApp.router(
      title: 'Momentum',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: momentumTheme(Brightness.light),
      darkTheme: momentumTheme(Brightness.dark),
      themeMode: settings?.themeMode ?? ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
