import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/services/firestore_db.dart';

/// Reads public charging stations (collection "stations") around a point.
///
/// How it keeps Firestore reads low:
///  * The map is cut into horizontal "bands" 0.05 degrees tall (about 5.5 km).
///    A band is fetched with ONE query on the single field `lat`
///    (no composite index needed) and kept in memory for 30 minutes.
///  * Moving the map inside bands we already have costs 0 reads.
///  * The exact "within N km" filter is done on the phone.
class StationRepository {
  StationRepository({FirebaseFirestore? db}) : _db = db ?? powerbunkDb();

  final FirebaseFirestore _db;

  static const double _bandDeg = 0.05;
  static const Duration _ttl = Duration(minutes: 30);

  final Map<int, _Band> _bands = {};
  final Map<int, Future<List<Station>>> _inFlight = {};

  int _bandOf(double lat) => (lat / _bandDeg).floor();

  /// Stations within [radiusKm] of the point, nearest first.
  Future<List<StationHit>> nearby({
    required double lat,
    required double lng,
    double radiusKm = 5,
  }) async {
    // 1 degree of latitude is about 111 km. A small pad avoids edge cases.
    final double dLat = radiusKm / 111.0 + 0.0005;
    final int from = _bandOf(lat - dLat);
    final int to = _bandOf(lat + dLat);

    final List<List<Station>> bands = await Future.wait([
      for (int b = from; b <= to; b++) _band(b),
    ]);

    final Set<String> seen = {};
    final List<StationHit> hits = [];
    for (final List<Station> list in bands) {
      for (final Station s in list) {
        if (!seen.add(s.id)) continue;
        final double km =
            Geolocator.distanceBetween(lat, lng, s.lat, s.lng) / 1000;
        if (km <= radiusKm) hits.add(StationHit(s, km));
      }
    }
    hits.sort((a, b) => a.km.compareTo(b.km));
    return hits;
  }

  /// Forget everything we cached (for a manual refresh).
  void clearCache() => _bands.clear();

  Future<List<Station>> _band(int index) {
    final _Band? cached = _bands[index];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _ttl) {
      return Future.value(cached.stations);
    }
    // If the same band is already being fetched, share that request.
    return _inFlight[index] ??= _fetch(index).whenComplete(() {
      _inFlight.remove(index);
    });
  }

  Future<List<Station>> _fetch(int index) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _db
        .collection('stations')
        .where('lat', isGreaterThanOrEqualTo: index * _bandDeg)
        .where('lat', isLessThan: (index + 1) * _bandDeg)
        .get();

    final List<Station> list = [];
    for (final QueryDocumentSnapshot<Map<String, dynamic>> d in snap.docs) {
      final Station? s = Station.tryFromDoc(d);
      if (s != null) list.add(s);
    }
    _bands[index] = _Band(list, DateTime.now());
    return list;
  }

  /// TEMPORARY check for Step 4c. Prints to the console only.
  /// Remove the call in main.dart after Step 4d.
  Future<void> debugCheck() async {
    try {
      debugPrint('[stations] starting check');
      final Stopwatch first = Stopwatch()..start();
      final List<StationHit> hits =
      await nearby(lat: 13.0827, lng: 80.2707, radiusKm: 5);
      first.stop();
      debugPrint('[stations] within 5 km of central Chennai: ${hits.length} '
          '(${first.elapsedMilliseconds} ms, from Firestore)');
      for (final StationHit h in hits.take(3)) {
        debugPrint('[stations]   ${h.km.toStringAsFixed(1)} km  '
            '${h.station.name}  '
            '[${h.station.connectorsLabel}] '
            '${h.station.ports} ports  ${h.station.powerLabel ?? "kW unknown"}');
      }
      final Stopwatch second = Stopwatch()..start();
      await nearby(lat: 13.0827, lng: 80.2707, radiusKm: 5);
      second.stop();
      debugPrint('[stations] same search again: ${second.elapsedMilliseconds} ms '
          '(should be about 0-5 ms: served from the cache)');
    } catch (e) {
      debugPrint('[stations] check failed: $e');
    }
  }
}

class _Band {
  const _Band(this.stations, this.fetchedAt);

  final List<Station> stations;
  final DateTime fetchedAt;
}
