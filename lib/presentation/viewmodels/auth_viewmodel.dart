import 'package:eldersense/domain/entities/user_profile.dart';
import 'package:eldersense/providers/service_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// ── Persistent device identity ────────────────────────────────────────────────

/// Generates and persists a unique device ID on first run.
/// This IS the senior's userId — no Firebase Auth required.
final deviceIdProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  var id = prefs.getString('device_id');
  if (id == null) {
    // Short 8-char ID — readable for sharing / debugging.
    id = const Uuid().v4().replaceAll('-', '').substring(0, 8).toUpperCase();
    await prefs.setString('device_id', id);
  }
  return id;
});

// ── Auth stream ───────────────────────────────────────────────────────────────

final authViewModelProvider = StreamProvider<UserProfile?>((ref) async* {
  final deviceId = await ref.watch(deviceIdProvider.future);
  yield UserProfile(id: deviceId, name: 'ElderSense User');
});

// ── Imperative helpers ────────────────────────────────────────────────────────

class AuthActions {
  AuthActions(this._ref);
  final Ref _ref;

  Future<String> startPhoneVerification(String phone) =>
      _ref.read(authRepositoryProvider).startPhoneVerification(phone);

  Future<UserProfile> confirmCode({
    required String phone,
    required String verificationId,
    required String code,
  }) =>
      _ref.read(authRepositoryProvider).signInWithPhone(
            phone: phone,
            verificationId: verificationId,
            smsCode: code,
          );

  Future<void> signOut() => _ref.read(authRepositoryProvider).signOut();
}

final authActionsProvider = Provider<AuthActions>(AuthActions.new);
