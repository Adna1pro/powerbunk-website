import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'repositories.dart';
import 'dart:async';

/// Phase 2 answers live in users/{uid}/chargers/{id}.details.
class FirestoreRegistrationRepository implements RegistrationRepository {
  FirestoreRegistrationRepository(this._doc);

  final DocumentReference<Map<String, dynamic>> _doc;

  @override
  Future<Registration?> load() async {
    final snap = await _doc.get();
    final d = snap.data()?['details'];
    if (d is! Map || d.isEmpty) return null;
    final r = Registration.fromJson(Map<String, dynamic>.from(d));
    // Reopened after a submit (changes needed, or approved earlier):
    // allow editing and submitting again.
    final bool wasSent =
        r.status == RegStatus.finalReview || r.status == RegStatus.verified;
    final bool inFinalCheck = snap.data()?['status'] == 'under_review';
    return wasSent && !inFinalCheck
        ? r.copyWith(status: RegStatus.corrections)
        : r;
  }

  @override
  Future<void> save(Registration r) => _doc.update({
    'details': r.toJson(),
    // Submitting: send it to the team's final check.
    if (r.status == RegStatus.finalReview) ...{
      'status': 'under_review',
      'detailsVersion': 2,
    },
  });
}