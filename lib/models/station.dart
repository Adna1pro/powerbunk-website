import 'package:cloud_firestore/cloud_firestore.dart';

/// A public charging station (Open Charge Map, OpenStreetMap or manual).
/// Comes from the stations file (StationIndex) or, until 8b is finished,
/// from Firestore stations/{id}.
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.connectors,
    required this.ports,
    required this.kwPerPort,
    required this.kwMax,
    required this.operator,
    required this.source,
    required this.otherNames,
    this.price,
    this.hostUid,
    this.accepting = false,
    this.busy = false,
  });

  final String id; // ocm_<id>, osm_<n|w|r><id> or manual_<id>
  final String name;
  final String address;
  final double lat;
  final double lng;

  /// e.g. ['CCS2', 'Type 2']
  final List<String> connectors;
  final int ports;
  final List<double> kwPerPort;
  final double? kwMax;
  final String? operator;

  /// 'ocm' (Open Charge Map), 'osm' (OpenStreetMap), 'manual' or
  /// 'powerbunk' (a host's charger listed on Powerbunk, id "pb_<chargerId>").
  final String source;

  /// Powerbunk chargers only: price per kWh, owner, and live state.
  final int? price;
  final String? hostUid;
  final bool accepting; // the host takes requests now
  final bool busy; // a driver is charging there now

  /// Other names of the same place (when two rows were merged).
  final List<String> otherNames;

  bool get isOpenChargeMap => source == 'ocm';
  bool get isPowerbunk => source == 'powerbunk';

  /// The host's charger id (Powerbunk chargers only).
  String get chargerId => id.startsWith('pb_') ? id.substring(3) : id;

  /// "Available", "In use" or "Not taking requests" (Powerbunk only).
  String? get liveStatus => !isPowerbunk
      ? null
      : busy
          ? 'In use'
          : accepting
              ? 'Available'
              : 'Not taking requests';
  bool get isOpenStreetMap => source == 'osm';

  static const Set<String> _dcTypes = {
    'CCS1', 'CCS2', 'CHAdeMO', 'GB/T', 'Tesla',
  };
  static const Set<String> _acTypes = {
    'Type 1', 'Type 2', 'Type 3', '3-pin',
  };

  /// ESTIMATE from the connector names (not confirmed by the operator).
  bool get hasDc => connectors.any(_dcTypes.contains);
  bool get hasAc => connectors.any(_acTypes.contains);

  /// "AC", "DC" or "AC + DC"; null when we cannot tell.
  String? get acDcLabel {
    if (hasAc && hasDc) return 'AC + DC';
    if (hasDc) return 'DC';
    if (hasAc) return 'AC';
    return null;
  }

  /// "60 kW", "7.4 kW", or null when unknown.
  String? get powerLabel {
    final double? k = kwMax;
    if (k == null || k <= 0) return null;
    return k == k.roundToDouble() ? '${k.round()} kW' : '${k.toStringAsFixed(1)} kW';
  }

  String get connectorsLabel => connectors.join(', ');

  static List<String> _strings(Object? v) {
    if (v is List) {
      return v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    if (v is String) {
      return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  /// One row of stations.v1.json. [ix] maps a field name to its position
  /// (built from the file's "fields" list). Returns null for a bad row.
  static Station? fromRow(List<dynamic> r, Map<String, int> ix) {
    Object? at(String k) {
      final int? i = ix[k];
      return (i == null || i >= r.length) ? null : r[i];
    }

    final double? lat = (at('lat') as num?)?.toDouble();
    final double? lng = (at('lng') as num?)?.toDouble();
    final Object? id = at('id');
    if (lat == null || lng == null || id == null) return null;

    final String name = (at('name')?.toString() ?? '').trim();
    final String op = (at('operator')?.toString() ?? '').trim();
    return Station(
      id: id.toString(),
      name: name.isEmpty ? 'Charging station' : name,
      address: (at('address')?.toString() ?? '').trim(),
      lat: lat,
      lng: lng,
      connectors: _strings(at('connectors')),
      ports: (at('ports') as num?)?.toInt() ?? 0,
      kwPerPort: const [],
      kwMax: (at('kwMax') as num?)?.toDouble(),
      operator: op.isEmpty ? null : op,
      source: (at('src') as String?) ?? 'ocm',
      otherNames: const [],
    );
  }

  /// Returns null for documents we must not show (hidden, or without a
  /// position). The 248 Google documents have no lat/lng and are hidden,
  /// so they never reach the UI.
  static Station? tryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic>? d = doc.data();
    if (d == null) return null;
    if (d['hidden'] == true) return null;
    final double? lat = (d['lat'] as num?)?.toDouble();
    final double? lng = (d['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    List<double> numbers(Object? v) => v is List
        ? v.whereType<num>().map((e) => e.toDouble()).toList()
        : const [];

    final String name = ((d['name'] as String?) ?? '').trim();
    return Station(
      id: doc.id,
      name: name.isEmpty ? 'Charging station' : name,
      address: ((d['address'] as String?) ?? '').trim(),
      lat: lat,
      lng: lng,
      connectors: _strings(d['connectors']),
      ports: (d['ports'] as num?)?.toInt() ?? 0,
      kwPerPort: numbers(d['kwPerPort']),
      kwMax: (d['kwMax'] as num?)?.toDouble(),
      operator: (d['operator'] as String?)?.trim(),
      source: (d['source'] as String?) ?? 'ocm',
      otherNames: _strings(d['otherNames']),
    );
  }
}

/// A station plus how far it is from the point we searched around.
class StationHit {
  const StationHit(this.station, this.km);

  final Station station;
  final double km;
}