import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:powerbunkhost/services/otp_service.dart';

/// TEMPORARY (until the Firebase Blaze plan or the company SMS API exists).
///
/// No SMS is sent. The OTP screen fills [demoCode] by itself; when it is
/// "verified" we sign the device in with Firebase ANONYMOUS auth, so every
/// Firestore rule and screen keeps working exactly as before.
///
/// The phone number the user typed is stored on their profile, but it is NOT
/// verified. When real OTP is possible, swap this for FirebaseOtpService
/// in main.dart (one line).
class DemoOtpService implements OtpService {
  DemoOtpService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  static const String demoCode = '123456';
  final FirebaseAuth _auth;

  @override
  Future<void> sendOtp(String phoneE164) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<bool> verifyOtp(String phoneE164, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (code != demoCode) return false;
    try {
      if (_auth.currentUser == null) await _auth.signInAnonymously();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Anonymous sign-in failed: ${e.code} ${e.message}');
      switch (e.code) {
        case 'operation-not-allowed':
          throw const OtpVerifyException(
            'Anonymous sign-in is switched off in Firebase. Enable it in '
                'Authentication > Sign-in method.',
          );
        case 'network-request-failed':
          throw const OtpVerifyException(
            'No internet connection. Please try again.',
          );
        default:
          throw OtpVerifyException(
            "Couldn't continue (${e.code}). Please try again.",
          );
      }
    }
  }

  /// Non-null = the OTP screen fills the code itself and blocks typing.
  @override
  String? get debugAutofillCode => demoCode;
}