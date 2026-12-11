import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:powerbunkhost/app_shell.dart';
import 'package:powerbunkhost/services/station_index.dart';
import 'package:powerbunkhost/core/theme.dart';
import 'package:powerbunkhost/firebase_options.dart';
import 'package:powerbunkhost/services/report_repository.dart';
import 'package:powerbunkhost/services/saved_repository.dart';
import 'package:powerbunkhost/services/auth_service.dart';
import 'package:powerbunkhost/services/charger_repository.dart';
import 'package:powerbunkhost/services/demo_otp_service.dart';
import 'package:powerbunkhost/services/host_registration_service.dart';
import 'package:powerbunkhost/services/otp_service.dart';
import 'package:powerbunkhost/services/station_repository.dart';
import 'package:powerbunkhost/services/user_repository.dart';
import 'package:powerbunkhost/services/vehicle_repository.dart';
import 'package:powerbunkhost/services/ocm_service.dart';
import 'package:powerbunkhost/services/public_charger_repository.dart';
import 'package:powerbunkhost/services/request_repository.dart';
import 'package:powerbunkhost/state/onboarding_state.dart';
import 'package:powerbunkhost/widgets/auth_gate.dart';
import 'package:provider/provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Firebase connected to: ${Firebase.app().options.projectId}');
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Firebase restores a saved login from the device. The first event of
  // this stream says who is logged in right now (null = nobody).
  // From here on, AuthGate creates / updates the profile and picks the
  // first screen (phone number, or dashboard).
  final User? savedUser = await FirebaseAuth.instance.authStateChanges().first;

  runApp(PowerbunkHostApp(startLoggedIn: savedUser != null));
}

class PowerbunkHostApp extends StatelessWidget {
  const PowerbunkHostApp({super.key, this.startLoggedIn = false});

  final bool startLoggedIn;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Not used for login any more (the OTP screen is skipped); the
        // onboarding state still expects an OtpService until real SMS exists.
        Provider<OtpService>(create: (_) => DemoOtpService()),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserRepository>(create: (_) => UserRepository()),
        Provider<ChargerRepository>(create: (_) => ChargerRepository()),
        Provider<StationRepository>(create: (_) => StationRepository()),
        Provider<StationIndex>(
          create: (_) => StationIndex()..init(),
          lazy: false,
          dispose: (_, s) => s.dispose(),
        ),
        Provider<SavedRepository>(create: (_) => SavedRepository()),
        Provider<VehicleRepository>(create: (_) => VehicleRepository()),
        Provider<RequestRepository>(create: (_) => RequestRepository()),
        Provider<PublicChargerRepository>(
            create: (_) => PublicChargerRepository()),
        Provider<OcmService>(create: (_) => OcmService()),
        Provider<ReportRepository>(create: (_) => ReportRepository()),
        Provider<HostRegistrationService>(
          create: (_) => MockHostRegistrationService(),
        ),
        ChangeNotifierProvider<OnboardingState>(
          create: (ctx) => OnboardingState(
            ctx.read<OtpService>(),
            registration: ctx.read<HostRegistrationService>(),
            users: ctx.read<UserRepository>(),
            chargers: ctx.read<ChargerRepository>(),
            // AuthGate moves this to the phone screen or the dashboard once
            // the account is loaded.
            initialStep:
            startLoggedIn ? OnboardingStep.dashboard : OnboardingStep.phone,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Powerbunk',
        debugShowCheckedModeBanner: false,
        theme: buildPbTheme(),
        home: const AuthGate(child: AppShell()),
      ),
    );
  }
}

