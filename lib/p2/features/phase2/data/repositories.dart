// lib/features/phase2/data/repositories.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

abstract class Phase1Repository {
  Future<Phase1Data> load();
  Future<bool> isApproved();
}

class MockPhase1Repository implements Phase1Repository {
  @override
  Future<Phase1Data> load() async => Phase1Data.fallback;

  @override
  Future<bool> isApproved() async => false;
}

abstract class RegistrationRepository {
  Future<Registration?> load();
  Future<void> save(Registration r);
}

class LocalRegistrationRepository implements RegistrationRepository {
  LocalRegistrationRepository([this.key = 'phase2_registration_v1']);
  final String key;

  @override
  Future<Registration?> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(key);
      if (s == null) return null;
      return Registration.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Registration r) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(r.toJson()));
  }
}

// Swap these overrides with Firebase implementations later.
final phase1RepoProvider = Provider<Phase1Repository>((_) => MockPhase1Repository());
final registrationRepoProvider =
    Provider<RegistrationRepository>((_) => LocalRegistrationRepository());
