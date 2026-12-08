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

/// What the host sees, worked out from status + detailsVersion + live +
/// whether Phase 2 answers are saved. The rules decide who may change what.
enum ChargerStage {
  review,
  addDetails,
  detailsInProgress,
  finalCheck,
  verified,
  live,
  changesNeeded,
  rejected,
  suspended,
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
    this.detailsVersion = 0,
    this.live = false,
    this.hasDraft = false,
    this.note,
    this.notifiedStage,
    this.price,
    this.gunCount = 0,
  });

  /// Values of the "status" field. Hosts can only move a charger to
  /// under_review; the Powerbunk team sets the others (see the rules).
  static const String underReview = 'under_review';
  static const String approved = 'approved';
  static const String needsChanges = 'needs_changes';
  static const String rejected = 'rejected';
  static const String suspended = 'suspended';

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
  /// existed), "approved", "needs_changes", "rejected" or "suspended".
  final String status;

  /// 2 = the Phase 2 details were submitted.
  final int detailsVersion;
  final bool live;

  /// Phase 2 answers are saved but not submitted yet.
  final bool hasDraft;

  /// The team's note (changes needed / not approved).
  final String? note;

  /// Which stage the host was last told about (so each is announced once).
  final String? notifiedStage;

  /// From the Phase 2 answers (details map). Null until submitted.
  final int? price;
  final int gunCount;

  /// Phase 1 review passed.
  bool get isApproved => status == approved;

  ChargerStage get stage {
    final bool done = detailsVersion >= 2;
    if (status == approved) {
      if (!done) {
        return hasDraft
            ? ChargerStage.detailsInProgress
            : ChargerStage.addDetails;
      }
      return live ? ChargerStage.live : ChargerStage.verified;
    }
    if (status == needsChanges) return ChargerStage.changesNeeded;
    if (status == rejected) return ChargerStage.rejected;
    if (status == suspended) return ChargerStage.suspended;
    return done ? ChargerStage.finalCheck : ChargerStage.review;
  }

  /// Text shown on the badge.
  String get statusLabel => switch (stage) {
    ChargerStage.review => 'Under review',
    ChargerStage.addDetails => 'Approved',
    ChargerStage.detailsInProgress => 'Details in progress',
    ChargerStage.finalCheck => 'Final check',
    ChargerStage.verified =>
    notifiedStage == 'live' ? 'Paused' : 'Verified',
    ChargerStage.live => 'Live',
    ChargerStage.changesNeeded => 'Changes needed',
    ChargerStage.rejected => 'Not approved',
    ChargerStage.suspended => 'Suspended',
  };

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
    final Object? det = d['details'];
    final Map<String, dynamic> dm =
    det is Map ? Map<String, dynamic>.from(det) : const {};
    final Object? rawPrice = dm['price'];
    final Object? rawGuns = dm['guns'];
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
      detailsVersion: (d['detailsVersion'] as num?)?.toInt() ?? 0,
      live: d['live'] == true,
      hasDraft: d['details'] is Map && (d['details'] as Map).isNotEmpty,
      note: (d['reviewNote'] ?? d['rejectionReason']) as String?,
      notifiedStage: d['notifiedStage'] as String?,
      price: rawPrice is num ? rawPrice.toInt() : null,
      gunCount: rawGuns is List ? rawGuns.length : 0,
    );
  }

  /// Only for creating a charger. The review fields, detailsVersion and
  /// live are never written by the app on create (the rules forbid it).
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