abstract interface class AccessTokenProvider {
  Future<String?> getAccessToken();
}

abstract interface class ApiClient {
  Future<Map<String, Object?>> get(String path);

  Future<Map<String, Object?>> post(String path, {Map<String, Object?>? body});

  Future<Map<String, Object?>> patch(String path, {Map<String, Object?>? body});

  Future<void> delete(String path);
}

/// Keeps the Flutter app runnable until the public Node.js API is implemented.
///
/// Feature repositories depend on domain interfaces, so replacing local
/// persistence with a REST-backed repository does not require widget changes.
final class DeferredApiClient implements ApiClient {
  const DeferredApiClient();

  Never _unavailable() => throw const ApiUnavailableException();

  @override
  Future<void> delete(String path) async => _unavailable();

  @override
  Future<Map<String, Object?>> get(String path) async => _unavailable();

  @override
  Future<Map<String, Object?>> patch(
    String path, {
    Map<String, Object?>? body,
  }) async => _unavailable();

  @override
  Future<Map<String, Object?>> post(
    String path, {
    Map<String, Object?>? body,
  }) async => _unavailable();
}

class ApiUnavailableException implements Exception {
  const ApiUnavailableException();

  @override
  String toString() => 'The Momentum API has not been configured yet.';
}
