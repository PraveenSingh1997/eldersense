import 'dart:async';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eldersense/core/constants/app_constants.dart';

/// Manages senior ↔ guard linking via short alphanumeric invite codes.
///
/// Flow:
///   Senior  → createInvite(seniorId)  → returns "X7K2PQ"
///   Guard   → acceptInvite("X7K2PQ", guardId) → persists link in Supabase
///             + saves seniorId locally in SharedPreferences
class InviteService {
  InviteService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _prefKey = 'watched_senior_id';
  static const _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // ── Senior side ─────────────────────────────────────────────────────────────

  /// Creates a 6-char invite code valid for 48 h.
  /// Returns the code immediately; the Supabase write runs in the background.
  Future<String> createInvite(String seniorId) async {
    final code = _generateCode();
    unawaited(
      _client.from(AppConstants.invitesCollection).insert({
        'code': code,
        'senior_id': seniorId,
        'expires_at': DateTime.now()
            .add(const Duration(hours: 48))
            .toUtc()
            .toIso8601String(),
        'accepted': false,
      }).timeout(const Duration(seconds: 8)).catchError((_) {}),
    );
    return code;
  }

  // ── Guard side ───────────────────────────────────────────────────────────────

  /// Links this guard to a senior.
  ///
  /// Strategy (fallback chain):
  ///  1. Try Supabase invite lookup (6-char code).
  ///  2. If Supabase is unreachable / lookup fails, treat the input as
  ///     the senior's Device ID directly — works without any server setup.
  ///
  /// Returns the seniorId and persists it in SharedPreferences.
  Future<String> acceptInvite(String code, String guardId) async {
    final cleaned = code.toUpperCase().trim();
    String seniorId;

    try {
      final rows = await _client
          .from(AppConstants.invitesCollection)
          .select()
          .eq('code', cleaned)
          .limit(1)
          .timeout(const Duration(seconds: 5));

      if (rows.isEmpty) {
        seniorId = cleaned;
      } else {
        final data = rows.first;
        if (data['accepted'] == true) {
          throw InviteError('This code has already been used.');
        }
        final expiresAt = DateTime.parse(data['expires_at'] as String);
        if (DateTime.now().isAfter(expiresAt)) {
          throw InviteError('Code expired. Ask the senior for a new one.');
        }
        seniorId = data['senior_id'] as String;

        // Best-effort: mark invite used + store guard link
        unawaited(_markAccepted(cleaned, guardId, seniorId).catchError((_) {}));
      }
    } catch (e) {
      if (e is InviteError) rethrow;
      seniorId = cleaned;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, seniorId);
    return seniorId;
  }

  Future<void> _markAccepted(
      String code, String guardId, String seniorId) async {
    await _client
        .from(AppConstants.invitesCollection)
        .update({'accepted': true, 'accepted_by': guardId}).eq('code', code);
    await _client.from(AppConstants.guardLinksCollection).upsert({
      'guard_id': guardId,
      'senior_id': seniorId,
    });
  }

  /// Returns the persisted seniorId for this guard device, or null.
  static Future<String?> loadLinkedSeniorId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKey);
  }

  /// Clears the local guard link (unlink).
  static Future<void> clearLink() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
  }

  String _generateCode() {
    final rng = Random.secure();
    return List.generate(6, (_) => _chars[rng.nextInt(_chars.length)]).join();
  }
}

class InviteError implements Exception {
  InviteError(this.message);
  final String message;
  @override
  String toString() => message;
}
