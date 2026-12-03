import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:powerbunkhost/services/firestore_db.dart';

/// Who this device is logged in as: the phone number (E.164, "+919876543210").
///
/// Every account lives at users/{phone}, so one number = one account on
/// every device. The anonymous Firebase login only gives Firestore a
/// signed-in session; sessions/{anonymous uid} remembers the phone number
/// so the app can restore it after a restart.
///
/// DEMO ONLY: nothing proves who owns a number until real OTP exists.
class AccountSession {
  AccountSession._();
  static final AccountSession instance = AccountSession._();

  String _phone = '';

  /// The account id (the phone number). Empty = nobody logged in.
  String get id => _phone;
  bool get isActive => _phone.isNotEmpty;

  DocumentReference<Map<String, dynamic>> _sessionRef(String authUid) =>
      powerbunkDb().collection('sessions').doc(authUid);

  /// true if an account for this number already exists.
  Future<bool> accountExists(String phoneE164) async {
    final s = await powerbunkDb().collection('users').doc(phoneE164).get();
    return s.exists;
  }

  /// Call after the OTP is verified: this device is now [phoneE164].
  Future<void> begin(String phoneE164) async {
    _phone = phoneE164;
    final fb = FirebaseAuth.instance.currentUser;
    if (fb == null) return;
    try {
      await _sessionRef(fb.uid).set({
        'phone': phoneE164,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Saving the session failed: $e');
    }
  }

  /// Call at startup: returns the phone number this device was logged in
  /// as, or '' if there is none.
  Future<String> restore() async {
    final fb = FirebaseAuth.instance.currentUser;
    if (fb == null) {
      _phone = '';
      return '';
    }
    try {
      final s = await _sessionRef(fb.uid).get();
      _phone = (s.data()?['phone'] as String?) ?? '';
    } catch (e) {
      debugPrint('Restoring the session failed: $e');
      _phone = '';
    }
    return _phone;
  }

  /// Call on log out and when an account is deleted.
  Future<void> end() async {
    final fb = FirebaseAuth.instance.currentUser;
    _phone = '';
    if (fb == null) return;
    try {
      await _sessionRef(fb.uid).delete();
    } catch (e) {
      debugPrint('Ending the session failed: $e');
    }
  }
}