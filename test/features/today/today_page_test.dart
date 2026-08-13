import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/features/auth/domain/app_user.dart';
import 'package:momentum/features/today/presentation/today_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('shows the calm empty state when there are no tasks', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream.value(
              const AppUser(id: 'user-1', displayName: 'Rodrigo'),
            ),
          ),
          tasksProvider.overrideWith((ref) => Stream.value(const [])),
          connectivityProvider.overrideWith(
            (ref) => Stream.value(const [ConnectivityResult.wifi]),
          ),
        ],
        child: const MaterialApp(home: TodayPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Rodrigo'), findsOneWidget);
    expect(find.text('Seu dia ainda está leve'), findsOneWidget);
    expect(find.text('Escolher a primeira'), findsOneWidget);
    expect(find.text('Escolher prioridade'), findsNWidgets(3));
  });

  testWidgets('supports 200 percent text without layout exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => Stream.value(
              const AppUser(id: 'user-1', displayName: 'Rodrigo'),
            ),
          ),
          tasksProvider.overrideWith((ref) => Stream.value(const [])),
          connectivityProvider.overrideWith(
            (ref) => Stream.value(const [ConnectivityResult.wifi]),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const TodayPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
