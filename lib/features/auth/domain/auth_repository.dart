import 'package:momentum/features/auth/domain/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> continueAsGuest({String? displayName});

  Future<void> signOut();

  Future<void> deleteAccount();
}
