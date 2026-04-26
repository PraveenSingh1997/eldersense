import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_profile_model.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserProfile? _cached;

  @override
  UserProfile? get currentUser => _cached;

  @override
  Stream<UserProfile?> authStateChanges() {
    return _auth
        .authStateChanges()
        .asyncMap((user) async {
      if (user == null) {
        _cached = null;
        return null;
      }
      final profile = await _fetchOrCreateProfile(user);
      _cached = profile;
      return profile;
    });
  }

  @override
  Future<String> startPhoneVerification(String phone) async {
    final completer = Completer<String>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (_) {/* auto-retrieval; ignored here */},
      verificationFailed: (e) => completer.completeError(
        AuthFailure(e.message ?? 'Verification failed', cause: e),
      ),
      codeSent: (verificationId, _) => completer.complete(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
    return completer.future;
  }

  @override
  Future<UserProfile> signInWithPhone({
    required String phone,
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final cred = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(cred);
      final user = result.user!;
      final profile = await _fetchOrCreateProfile(user, phone: phone);
      _cached = profile;
      return profile;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Could not sign in', cause: e);
    }
  }

  @override
  Future<void> signOut() async {
    _cached = null;
    await _auth.signOut();
  }

  Future<UserProfile> _fetchOrCreateProfile(
    fb.User user, {
    String? phone,
  }) async {
    final fallback = UserProfile(
      id: user.uid,
      name: user.displayName ?? 'ElderSense User',
      phone: phone ?? user.phoneNumber,
    );
    try {
      final docRef = _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid);
      final snap = await docRef
          .get()
          .timeout(const Duration(seconds: 6));
      if (snap.exists) {
        return UserProfileMapper.fromDoc(snap);
      }
      await docRef
          .set(fallback.toFirestore())
          .timeout(const Duration(seconds: 6));
      return fallback;
    } catch (_) {
      return fallback;
    }
  }
}
