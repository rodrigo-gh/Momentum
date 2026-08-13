import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.hasCompletedOnboarding = false,
    this.reduceMotion = false,
    this.hapticsEnabled = true,
    this.dayReviewHour = 20,
  });

  final ThemeMode themeMode;
  final bool hasCompletedOnboarding;
  final bool reduceMotion;
  final bool hapticsEnabled;
  final int dayReviewHour;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? hasCompletedOnboarding,
    bool? reduceMotion,
    bool? hapticsEnabled,
    int? dayReviewHour,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      dayReviewHour: dayReviewHour ?? this.dayReviewHour,
    );
  }
}
