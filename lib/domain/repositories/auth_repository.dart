import '../entities/user_profile.dart';

/// Abstracts authentication so the UI layer never talks to Firebase directly.
abstract class AuthRepository {
  /// Emits the current user (or `null` when signed out).
  Stream<UserProfile?> authStateChanges();

  Future<UserProfile> signInWithPhone({
    required String phone,
    required String verificationId,
    required String smsCode,
  });

  /// Triggers the phone-number verification flow. Returns a verificationId
  /// used by [signInWithPhone].
  Future<String> startPhoneVerification(String phone);

  Future<void> signOut();

  UserProfile? get currentUser;
}
