import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momentum/core/analytics/product_analytics.dart';
import 'package:momentum/core/api/api_contracts.dart';
import 'package:momentum/core/config/feature_flags.dart';
import 'package:momentum/core/database/app_database.dart';
import 'package:momentum/core/preferences/settings_repository.dart';
import 'package:momentum/features/auth/application/local_auth_repository.dart';
import 'package:momentum/features/auth/domain/app_user.dart';
import 'package:momentum/features/auth/domain/auth_repository.dart';
import 'package:momentum/features/planning/domain/day_summary.dart';
import 'package:momentum/features/planning/domain/day_summary_repository.dart';
import 'package:momentum/features/planning/domain/local_day_summary_repository.dart';
import 'package:momentum/features/settings/domain/app_settings.dart';
import 'package:momentum/features/tasks/data/local_task_repository.dart';
import 'package:momentum/features/tasks/domain/task_item.dart';
import 'package:momentum/features/tasks/domain/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final sharedPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) =>
      SharedPreferencesSettingsRepository(ref.watch(sharedPreferencesProvider)),
);

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<AppSettings> {
  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  @override
  Future<AppSettings> build() => _repository.load();

  Future<void> save(AppSettings Function(AppSettings current) change) async {
    final current = state.valueOrNull ?? await _repository.load();
    final next = change(current);
    state = AsyncData(next);
    await _repository.save(next);
  }

  Future<void> reset() async {
    await _repository.clear();
    state = const AsyncData(AppSettings());
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(ref.watch(sharedPreferencesProvider)),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => LocalTaskRepository(ref.watch(databaseProvider)),
);

final tasksProvider = StreamProvider<List<TaskItem>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);

final daySummaryRepositoryProvider = Provider<DaySummaryRepository>(
  (ref) => LocalDaySummaryRepository(ref.watch(databaseProvider)),
);

final daySummariesProvider = StreamProvider<List<DaySummary>>(
  (ref) => ref.watch(daySummaryRepositoryProvider).watchRecent(),
);

final connectivityProvider = StreamProvider<List<ConnectivityResult>>(
  (ref) => Connectivity().onConnectivityChanged,
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => const DeferredApiClient(),
);

final featureFlagsProvider = FutureProvider<FeatureFlags>(
  (ref) => const LocalFeatureFlagRepository().fetch(),
);

final productAnalyticsProvider = Provider<ProductAnalytics>(
  (ref) => const NoopProductAnalytics(),
);
