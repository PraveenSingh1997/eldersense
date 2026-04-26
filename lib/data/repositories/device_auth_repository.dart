import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:eldersense/core/errors/failures.dart';
import 'package:eldersense/domain/entities/user_profile.dart';
import 'package:eldersense/domain/repositories/auth_repository.dart';
import 'package:eldersense/data/models/user_profile_model.dart';

/// Device-ID based auth — no password or phone verification required.
/// A persistent 8-char UUID is generated once and stored in SharedPreferences.
class DeviceAuthRepository implements AuthRepository {
  static const _prefKey = 'device_id';

  UserProfile? _cached;

  @override
  UserProfile? get currentUser => _cached;

  @override
  Stream<UserProfile?> authStateChanges() async* {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_prefKey);
    if (id == null) {
      id = const Uuid().v4().replaceAll('-', '').substring(0, 8).toUpperCase();
      await prefs.setString(_prefKey, id);
    }
    final profile = UserProfile(id: id, name: 'ElderSense User');
    _cached = profile;

    // Best-effort upsert to Supabase users table.
    try {
      await Supabase.instance.client
          .from('users')
          .upsert(profile.toJson())
          .timeout(const Duration(seconds: 5));
    } catch (_) {}

    yield profile;
  }

  @override
  Future<String> startPhoneVerification(String phone) =>
      throw const AuthFailure('Phone auth not used in this build');

  @override
  Future<UserProfile> signInWithPhone({
    required String phone,
    required String verificationId,
    required String smsCode,
  }) =>
      throw const AuthFailure('Phone auth not used in this build');

  @override
  Future<void> signOut() async {
    _cached = null;
  }
}
