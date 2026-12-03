// ---------------------------------------------------------------------------
// OTP service layer.
// Screens only talk to [OtpService] (injected in main.dart). Nothing in the
// UI depends on HOW the code is sent or checked.
// ---------------------------------------------------------------------------

/// Everything collected during onboarding (see HANDOVER.md section 4b).
class HostRegistration {
  const HostRegistration({
    required this.phone,
    required this.role,
    required this.property,
    required this.facility,
    required this.charger,
    required this.lat,
    required this.lng,
    required this.addressTitle,
    required this.addressSubtitle,
    required this.notifyMe,
  });

  /// E.164, e.g. "+919876543210".
  final String phone;

  /// "host"
  final String role;

  /// "individual" | "commercial"
  final String? property;

  /// "socket" | "ev"
  final String? facility;

  /// "wallbox" | "portable" | "unsure"; only for facility == "ev"
  final String? charger;

  final double lat;
  final double lng;
  final String addressTitle;
  final String addressSubtitle;
  final bool notifyMe;

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'role': role,
        'property': property,
        'facility': facility,
        'charger': charger,
        'lat': lat,
        'lng': lng,
        'addressTitle': addressTitle,
        'addressSubtitle': addressSubtitle,
        'notifyMe': notifyMe,
      };
}

abstract class HostRegistrationService {
  /// Throws on failure; the UI shows an error toast and lets the user retry.
  Future<void> submit(HostRegistration data);
}

/// Used until the real backend exists.
class MockHostRegistrationService implements HostRegistrationService {
  @override
  Future<void> submit(HostRegistration data) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }
}
