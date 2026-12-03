import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// What we read from the chosen Google account.
class GoogleProfile {
  const GoogleProfile({required this.name, required this.email, this.photoUrl});

  final String name;
  final String email;
  final String? photoUrl;
}

class GoogleProfileException implements Exception {
  const GoogleProfileException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Lets the user pick a Google account so we can fill in their name and email.
///
/// This does NOT sign them into Firebase with Google: their phone login stays
/// the only login. We only read the profile, then sign the plugin out again
/// so the account chooser shows every time.
class GoogleProfileService {
  static bool _initialized = false;

  /// Returns null if the user closed the chooser.
  Future<GoogleProfile?> pick() async {
    final GoogleSignIn gs = GoogleSignIn.instance;
    try {
      if (!_initialized) {
        await gs.initialize();
        _initialized = true;
      }
      final GoogleSignInAccount account = await gs.authenticate();
      final profile = GoogleProfile(
        name: (account.displayName ?? '').trim(),
        email: account.email.trim(),
        photoUrl: account.photoUrl,
      );
      try {
        await gs.signOut();
      } catch (_) {}
      return profile;
    } on GoogleSignInException catch (e) {
      debugPrint('Google sign-in: ${e.code.name} ${e.description}');
      if (e.code.name == 'canceled') return null;
      throw const GoogleProfileException(
        "Couldn't open Google sign-in. Please try again.",
      );
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
      throw const GoogleProfileException(
        "Couldn't open Google sign-in. Please try again.",
      );
    }
  }
}