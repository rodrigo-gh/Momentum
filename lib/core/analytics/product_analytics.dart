abstract interface class ProductAnalytics {
  Future<void> track(String event, {Map<String, Object>? parameters});
}

/// Intentionally records nothing until consent-aware analytics is configured.
final class NoopProductAnalytics implements ProductAnalytics {
  const NoopProductAnalytics();

  @override
  Future<void> track(String event, {Map<String, Object>? parameters}) async {}
}
