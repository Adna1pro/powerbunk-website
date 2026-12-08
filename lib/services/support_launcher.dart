// lib/services/support_launcher.dart
import 'package:flutter/foundation.dart';

/// The dashboard registers how to open Support here. Any screen (Profile,
/// the PB logo on Charge) calls SupportLauncher.open?.call().
class SupportLauncher {
  SupportLauncher._();

  static VoidCallback? open;
}