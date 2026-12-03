import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:powerbunkhost/services/charger_repository.dart';
import 'package:powerbunkhost/services/user_repository.dart';

/// Log out and delete account.
///
/// OnboardingState already listens to FirebaseAuth: when the user becomes
/// null it resets the app to the phone screen. So these methods only have to
/// sign out / delete; the screens just need to close the Profile page.
class AccountService {
  AccountService({
    required UserRepository users,
    required ChargerRepository chargers,
    FirebaseAuth? auth,
  })  : _users = users,
        _chargers = chargers,
        _auth = auth ?? FirebaseAuth.instance;

  final UserRepository _users;
  final ChargerRepository _chargers;
  final FirebaseAuth _auth;

  Future<void> logOut() => _auth.signOut();

  /// Removes all of the user's data, then the sign-in itself.
  ///
  /// Data goes FIRST (it needs the signed-in user to pass the Firestore
  /// rules). If Firebase then refuses to delete the sign-in (for example
  /// "requires-recent-login", which anonymous users cannot fix), the data is
  /// already gone, so we simply sign out.
  /// Throws if the data could not be deleted; the user can tap again.
  Future<void> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) return;
    final String uid = user.uid;

    await _chargers.deleteAllChargers(uid);
    await _users.deleteUserData(uid);

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      debugPrint('Deleting the sign-in failed (${e.code}); signing out.');
      await _auth.signOut();
    }
  }
}