import 'dart:async';

import 'package:momentum/features/auth/domain/app_user.dart';
import 'package:momentum/features/auth/domain/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

final class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  final StreamController<AppUser?> _changes = StreamController.broadcast();

  static const _idKey = 'auth.local_user_id';
  static const _nameKey = 'auth.local_display_name';

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield await _readUser();
    yield* _changes.stream;
  }

  @override
  Future<AppUser> continueAsGuest({String? displayName}) async {
    final name = displayName?.trim();
    final user = AppUser(
      id: const Uuid().v4(),
      displayName: name == null || name.isEmpty ? 'Você' : name,
    );
    await Future.wait([
      _preferences.setString(_idKey, user.id),
      _preferences.setString(_nameKey, user.displayName),
    ]);
    _changes.add(user);
    return user;
  }

  @override
  Future<void> deleteAccount() => signOut();

  @override
  Future<void> signOut() async {
    await Future.wait([
      _preferences.remove(_idKey),
      _preferences.remove(_nameKey),
    ]);
    _changes.add(null);
  }

  Future<AppUser?> _readUser() async {
    final id = await _preferences.getString(_idKey);
    if (id == null) return null;
    return AppUser(
      id: id,
      displayName: await _preferences.getString(_nameKey) ?? 'Você',
    );
  }
}
