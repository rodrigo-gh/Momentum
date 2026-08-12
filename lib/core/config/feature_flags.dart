class FeatureFlags {
  const FeatureFlags({
    this.adsEnabled = false,
    this.rhythmEnabled = true,
    this.completionCelebrationEnabled = true,
    this.dayReviewStartHour = 20,
    this.minimumSupportedVersion = '0.1.0',
    this.maintenanceMessage = '',
  });

  final bool adsEnabled;
  final bool rhythmEnabled;
  final bool completionCelebrationEnabled;
  final int dayReviewStartHour;
  final String minimumSupportedVersion;
  final String maintenanceMessage;
}

abstract interface class FeatureFlagRepository {
  Future<FeatureFlags> fetch();
}

/// Safe values used before Firebase Remote Config is connected.
final class LocalFeatureFlagRepository implements FeatureFlagRepository {
  const LocalFeatureFlagRepository();

  @override
  Future<FeatureFlags> fetch() async => const FeatureFlags();
}
