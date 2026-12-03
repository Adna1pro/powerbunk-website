import 'package:flutter/foundation.dart' show debugPrint;

/// Shared settings for Google web-service calls (Places, Routes, Geocoding).
/// The key and the app identity come from env.json (--dart-define-from-file).
class GoogleApi {
  static const String key = String.fromEnvironment('MAPS_API_KEY');
  static const String _pkg = String.fromEnvironment('ANDROID_PACKAGE');
  static const String _sha1 = String.fromEnvironment('ANDROID_SHA1');
  static const Duration timeout = Duration(seconds: 8);

  /// Google wants the certificate fingerprint as plain hex, no colons.
  static String get _cert => _sha1.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');

  /// Headers that tell Google this call comes from the Android app that the
  /// key is restricted to.
  static Map<String, String> headers({String? fieldMask, bool json = false}) =>
      {
        if (json) 'Content-Type': 'application/json',
        'X-Goog-Api-Key': key,
        if (fieldMask != null) 'X-Goog-FieldMask': fieldMask,
        if (_pkg.isNotEmpty) 'X-Android-Package': _pkg,
        if (_cert.isNotEmpty) 'X-Android-Cert': _cert,
      };

  /// Prints WHY Google refused a call (see the `flutter run` console).
  static void log(String api, int status, String body) {
    debugPrint('[Google $api] HTTP $status: $body');
    debugPrint('[Google] key set: ${key.isNotEmpty}, '
        'package: "$_pkg", cert length: ${_cert.length} (should be 40)');
  }
}