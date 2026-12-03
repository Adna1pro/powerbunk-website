import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/app_user.dart';
import 'package:flutter/services.dart';
import 'package:powerbunkhost/widgets/pb_wordmark.dart';
import 'package:powerbunkhost/screens/login_screen.dart';
import 'package:powerbunkhost/services/user_repository.dart';
import 'package:powerbunkhost/state/onboarding_state.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:provider/provider.dart';

/// Sits above the whole app and decides what to show:
///   not logged in            -> LoginScreen
///   old anonymous login      -> LoginScreen (secure your account)
///   logged in with a real account -> the app, starting at the right screen:
///       no mobile number yet -> phone screen, otherwise -> dashboard
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _routedUid; // the account the app is already set up for
  String? _routingUid; // the account being set up right now
  String? _error;
  String _syncKey = '';

  static String _keyOf(User u) => '${u.uid}|${u.email}|${u.displayName}';

  /// Creates / updates users/{uid} from the login, then picks the first screen.
  Future<void> _route(User user) async {
    final UserRepository users = context.read<UserRepository>();
    final OnboardingState nav = context.read<OnboardingState>();
    try {
      final AppUser u = await users.syncFromAuth(user);
      nav.goTo(
        u.phone.trim().isEmpty ? OnboardingStep.phone : OnboardingStep.dashboard,
        forward: true,
      );
      if (!mounted) return;
      setState(() {
        _routedUid = user.uid;
        _syncKey = _keyOf(user);
        _error = null;
      });
    } catch (e) {
      debugPrint('Setting up the account failed: $e');
      if (!mounted) return;
      setState(() {
        _routingUid = null;
        _error = "Couldn't load your account. Check your connection and "
            'try again.';
      });
    }
  }

  /// The name / email on the login can arrive a moment after the account
  /// (for example the name typed at sign-up): copy them into the profile.
  void _resync(User user) {
    final String k = _keyOf(user);
    if (k == _syncKey) return;
    _syncKey = k;
    _syncProfile(user);
  }

  Future<void> _syncProfile(User user) async {
    final UserRepository users = context.read<UserRepository>();
    try {
      await users.syncFromAuth(user);
    } catch (e) {
      debugPrint('Profile sync failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // userChanges also fires when an anonymous account gets linked.
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snap) {
        final User? user = snap.data;
        late final String kind;
        late final Widget body;

        if (user == null) {
          _routedUid = null;
          _routingUid = null;
          kind = 'login';
          body = const LoginScreen();
        } else if (user.isAnonymous) {
          _routedUid = null;
          _routingUid = null;
          kind = 'secure';
          body = const LoginScreen(secure: true);
        } else if (_routedUid != user.uid) {
          if (_routingUid != user.uid) {
            _routingUid = user.uid;
            _error = null;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _route(user);
            });
          }
          kind = 'loading';
          body = _error == null
              ? const _Loading()
              : _RouteError(
            message: _error!,
            onRetry: () => setState(() {
              _error = null;
              _routingUid = null;
            }),
          );
        } else {
          _resync(user);
          kind = 'app';
          body = widget.child;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(key: ValueKey(kind), child: body),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: ColoredBox(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PbWordmark(height: 80),
              SizedBox(height: 28),
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteError extends StatelessWidget {
  const _RouteError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PbColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Something went wrong', style: PbText.h1),
              const SizedBox(height: 8),
              Text(message, style: PbText.body),
              const SizedBox(height: 24),
              PbButton(label: 'Try again', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
