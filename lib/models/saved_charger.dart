import 'package:cloud_firestore/cloud_firestore.dart';

/// A public station the host saved. Lives at users/{uid}/saved/{stationId}.
/// Keeps a small snapshot (name, position) so the Saved list works even
/// before the station itself is loaded.
class SavedCharger {
  const SavedCharger({
    required this.stationId,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.tag,
    required this.label,
    required this.savedAt,
  });

  /// The tags a host can pick. The Firestore rules accept only these.
  static const List<String> tags = ['Home', 'Office', 'On my way'];

  static const int maxLabel = 40;

  final String stationId;
  final String name;
  final String address;
  final double lat;
  final double lng;

  /// One of [tags], or null.
  final String? tag;

  /// Optional custom text, up to [maxLabel] characters. Empty = none.
  final String label;
  final DateTime? savedAt;

  /// "Home · Near the mall", or "" when there is neither.
  String get chipText => [
        if (tag != null) tag!,
        if (label.isNotEmpty) label,
      ].join(' · ');

  static SavedCharger? tryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic>? d = doc.data();
    if (d == null) return null;
    final double? lat = (d['lat'] as num?)?.toDouble();
    final double? lng = (d['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    final String name = ((d['name'] as String?) ?? '').trim();
    final Object? t = d['tag'];
    final Object? ts = d['savedAt'];
    return SavedCharger(
      stationId: doc.id,
      name: name.isEmpty ? 'Charging station' : name,
      address: ((d['address'] as String?) ?? '').trim(),
      lat: lat,
      lng: lng,
      tag: t is String && tags.contains(t) ? t : null,
      label: ((d['label'] as String?) ?? '').trim(),
      savedAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}
