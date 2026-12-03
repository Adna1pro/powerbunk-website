import 'package:powerbunkhost/models/charger.dart';

/// Everything the Host / Charge / Support tabs need.
/// Built once in DashboardScreen from the live Firestore streams.
class HomeData {
  const HomeData({
    required this.chargers,
    required this.loading,
    required this.hasError,
    required this.firstName,
    required this.profileIncomplete,
    required this.notifCount,
  });

  final List<Charger> chargers;
  final bool loading;
  final bool hasError;
  final String firstName;
  final bool profileIncomplete;
  final int notifCount;

  bool get isEmpty => !loading && !hasError && chargers.isEmpty;
  int get approvedCount => chargers.where((c) => c.isApproved).length;
  int get reviewCount => chargers.length - approvedCount;

  /// "9+" style label for the bell badge; null = no badge.
  String? get bellLabel =>
      notifCount == 0 ? null : (notifCount > 9 ? '9+' : '$notifCount');
}
