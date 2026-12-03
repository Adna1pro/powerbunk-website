import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/services/firestore_db.dart';

/// Thrown when this host already reported this station.
class AlreadyReportedException implements Exception {
  const AlreadyReportedException();
}

/// Sends reports about public stations to the top-level "reports"
/// collection. Only the team admin can read them.
///
/// The document id is "<uid>_<stationId>", so one host can report one
/// station only once (a second write is an update, which the rules deny).
class ReportRepository {
  ReportRepository({FirebaseFirestore? db}) : _db = db ?? powerbunkDb();

  final FirebaseFirestore _db;

  static String _cut(String s, int max) =>
      s.length <= max ? s : s.substring(0, max);

  /// [reason] is one of: not_working, wrong_location, wrong_details,
  /// closed, other.
  Future<void> submit({
    required Station station,
    required String reason,
    String note = '',
  }) async {
    final User? u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Not signed in');
    try {
      await _db.collection('reports').doc('${u.uid}_${station.id}').set({
        'stationId': station.id,
        'stationName': _cut(station.name, 190),
        'source': station.source,
        'lat': station.lat,
        'lng': station.lng,
        'reason': reason,
        'note': _cut(note.trim(), 500),
        'uid': u.uid,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw const AlreadyReportedException();
      rethrow;
    }
  }
}