import 'package:flutter/material.dart';
import 'package:momentum/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);

  Future<void> clear();
}

final class SharedPreferencesSettingsRepository implements SettingsRepository {
  const SharedPreferencesSettingsRepository(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _themeKey = 'settings.theme';
  static const _onboardingKey = 'settings.onboarding_complete';
  static const _reduceMotionKey = 'settings.reduce_motion';
  static const _hapticsKey = 'settings.haptics';
  static const _dayReviewHourKey = 'settings.day_review_hour';

  @override
  Future<void> clear() async {
    await Future.wait([
      _preferences.remove(_themeKey),
      _preferences.remove(_onboardingKey),
      _preferences.remove(_reduceMotionKey),
      _preferences.remove(_hapticsKey),
      _preferences.remove(_dayReviewHourKey),
    ]);
  }

  @override
  Future<AppSettings> load() async {
    final themeName = await _preferences.getString(_themeKey);
    final theme = ThemeMode.values.where((value) => value.name == themeName);
    return AppSettings(
      themeMode: theme.isEmpty ? ThemeMode.system : theme.first,
      hasCompletedOnboarding:
          await _preferences.getBool(_onboardingKey) ?? false,
      reduceMotion: await _preferences.getBool(_reduceMotionKey) ?? false,
      hapticsEnabled: await _preferences.getBool(_hapticsKey) ?? true,
      dayReviewHour: await _preferences.getInt(_dayReviewHourKey) ?? 20,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _preferences.setString(_themeKey, settings.themeMode.name),
      _preferences.setBool(_onboardingKey, settings.hasCompletedOnboarding),
      _preferences.setBool(_reduceMotionKey, settings.reduceMotion),
      _preferences.setBool(_hapticsKey, settings.hapticsEnabled),
      _preferences.setInt(_dayReviewHourKey, settings.dayReviewHour),
    ]);
  }
}
