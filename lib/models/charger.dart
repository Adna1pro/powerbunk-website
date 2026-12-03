import 'package:cloud_firestore/cloud_firestore.dart';

enum ChargerKind { homeSocket, acCharger, portable, dcFast, evCharger }

extension ChargerKindX on ChargerKind {
  /// The words used in the auto-generated charger name.
  String get label {
    switch (this) {
      case ChargerKind.homeSocket:
        return 'Home Socket';
      case ChargerKind.acCharger:
        return 'AC Charger';
      case ChargerKind.portable:
        return 'Portable Charger';
      case ChargerKind.dcFast:
        return 'DC Fast Charger';
      case ChargerKind.evCharger:
        return 'EV Charger';
    }
  }
}

/// One listed charger. Lives at users/{uid}/chargers/{id}.
class Charger {
  const Charger({
    required this.id,
    required this.kind,
    required this.property,
    required this.lat,
    required this.lng,
    required this.addressTitle,
    required this.addressSubtitle,
    required this.locality,
    this.seq = 1,
    this.photoUrls = const [],
    this.customName,
    this.createdAt,
    this.status = underReview,
  });

  /// Review status values stored in the "status" field. The Powerbunk team
  /// changes this in the backend after checking the submitted details.
  static const String underReview = 'under_review';
  static const String approved = 'approved';

  final String id;
  final ChargerKind kind;
  final String property; // "individual" | "commercial"
  final double lat;
  final double lng;
  final String addressTitle;
  final String addressSubtitle;

  /// Neighbourhood used in the name, e.g. "Besant Nagar".
  final String locality;

  /// 1 for the first of this kind in this locality, 2 for the second...
  final int seq;
  final List<String> photoUrls;

  /// Set only if the host renames it by hand; beats the auto name.
  final String? customName;
  final DateTime? createdAt;

  /// "under_review" (default, also for chargers saved before this field
  /// existed) or "approved".
  final String status;

  bool get isApproved => status == approved;

  /// Text shown on the badge.
  String get statusLabel => isApproved ? 'Approved' : 'Under review';

  /// "Adithiya's Home Socket 2 at Besant Nagar".
  /// [firstName] comes from the user's profile and may be empty.
  String displayName(String firstName) {
    final custom = customName?.trim() ?? '';
    if (custom.isNotEmpty) return custom;

    String owner = '';
    if (firstName.isNotEmpty) {
      owner = firstName.toLowerCase().endsWith('s')
          ? "$firstName' "
          : "$firstName's ";
    }
    final type = seq > 1 ? '${kind.label} $seq' : kind.label;
    final place = locality.isEmpty ? '' : ' at $locality';
    return '$owner$type$place';
  }

  factory Charger.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['createdAt'];
    return Charger(
      id: doc.id,
      kind: ChargerKind.values.firstWhere(
            (k) => k.name == d['kind'],
        orElse: () => ChargerKind.evCharger,
      ),
      property: (d['property'] as String?) ?? 'individual',
      lat: (d['lat'] as num?)?.toDouble() ?? 0,
      lng: (d['lng'] as num?)?.toDouble() ?? 0,
      addressTitle: (d['addressTitle'] as String?) ?? '',
      addressSubtitle: (d['addressSubtitle'] as String?) ?? '',
      locality: (d['locality'] as String?) ?? '',
      seq: (d['seq'] as num?)?.toInt() ?? 1,
      photoUrls: List<String>.from(d['photoUrls'] ?? const []),
      customName: d['customName'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      status: (d['status'] as String?) ?? underReview,
    );
  }

  Map<String, dynamic> toMap() => {
    'kind': kind.name,
    'property': property,
    'lat': lat,
    'lng': lng,
    'addressTitle': addressTitle,
    'addressSubtitle': addressSubtitle,
    'locality': locality,
    'seq': seq,
    'photoUrls': photoUrls,
    'customName': customName,
    'status': status,
  };
}
