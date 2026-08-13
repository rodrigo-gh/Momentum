import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/app/theme.dart';
import 'package:momentum/features/auth/domain/app_user.dart';
import 'package:momentum/features/settings/domain/app_settings.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/today/presentation/today_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('today screen visual baseline', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final tasks = [
      TaskItem(
        id: 'one',
        title: 'Planejar a arquitetura da API',
        scheduledDate: now,
        priorityPosition: 1,
        createdAt: now,
        updatedAt: now,
      ),
      TaskItem(
        id: 'two',
        title: 'Caminhar por vinte minutos',
        scheduledDate: now,
        priorityPosition: 2,
        status: TaskStatus.completed,
        completedAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream.value(
              const AppUser(id: 'user-1', displayName: 'Rodrigo'),
            ),
          ),
          tasksProvider.overrideWith((ref) => Stream.value(tasks)),
          connectivityProvider.overrideWith(
            (ref) => Stream.value(const [ConnectivityResult.wifi]),
          ),
          settingsControllerProvider.overrideWith(_TestSettingsController.new),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: momentumTheme(Brightness.light),
          home: const TodayPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(TodayPage),
      matchesGoldenFile('goldens/today_light.png'),
    );
  });
}

class _TestSettingsController extends SettingsController {
  @override
  Future<AppSettings> build() async => const AppSettings();
}
