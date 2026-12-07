// lib/features/phase2/state/registration_controller.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/charger_config.dart';
import '../data/repositories.dart';
import '../models/models.dart';
import '../models/gun.dart';
import 'gun_actions.dart';


// ---------- pure helpers ----------
bool pending(Charger c) => c.cat == null && c.idStatus == IdStatus.pending;

bool connectorComplete(Charger c) => c.conn.isNotEmpty &&
    (!c.conn.contains('other') || c.otherConnector.trim().isNotEmpty);

bool gate(Charger c) {
  if (pending(c)) return !c.seen;
  final needsCat = (c.p1 == Phase1Charger.socket || c.p1 == Phase1Charger.dc) && c.cat == null;
  const needsConn = {
    Phase1Charger.portable,
    Phase1Charger.wallbox,
    Phase1Charger.acfast,
    Phase1Charger.dc,
  };
  return needsCat || (needsConn.contains(c.p1) && !connectorComplete(c));
}

bool ready(Registration r) {
  bool photosOk(List<Photo> p) => p.isNotEmpty && p.length <= 3 && p.every((x) => x.state == PhotoState.ok);
  return r.name.trim().isNotEmpty && r.vehicles.isNotEmpty && photosOk(r.parking) && r.chargers.isNotEmpty && r.common.valid && r.chargers.every((c) {
    if (!photosOk(c.photos) || c.cat == null || c.price == null) return false;
    final spec = ChargerConfig.of(c.cat!);
    final socket = c.cat == ChargerCat.socket6a || c.cat == ChargerCat.socket16a;
    return c.price! >= spec.min && c.price! <= spec.max && (socket || connectorComplete(c)) && gunsAndSerialOk(c) && (c.override == null || c.override!.valid);
  });
}

// ---------- providers ----------
final offlineProvider = StateProvider<bool>((_) => false);
final phase1Provider = StateProvider<Phase1Data>((_) => Phase1Data.fallback);
final regProvider = NotifierProvider<RegistrationController, Registration>(RegistrationController.new);
final bootProvider =
FutureProvider<void>((ref) => ref.read(regProvider.notifier).init());

class RegistrationController extends Notifier<Registration> {
  Timer? _timer;
  late Registration _latest;

  @override
  Registration build() {
    final repo = ref.read(registrationRepoProvider);
    // Leaving Phase 2 with a save still waiting: send it now.
    ref.onDispose(() {
      if (_timer?.isActive ?? false) {
        _timer!.cancel();
        repo.save(_latest).catchError((_) {});
      }
    });
    _latest = const Registration();
    return _latest;
  }

  // ---------- boot ----------
  Future<void> init() async {
    final p1Repo = ref.read(phase1RepoProvider);
    final p1 = await p1Repo.load();
    ref.read(phase1Provider.notifier).state = p1;
    final saved = await ref.read(registrationRepoProvider).load();
    if (saved != null) {
      _adopt(saved);
      return;
    }
    final approved = await p1Repo.isApproved();
    _adopt(_fromPhase1(p1, approved ? RegStatus.p1Approved : RegStatus.p1Review));
  }

  Registration _fromPhase1(Phase1Data p, RegStatus s) => Registration(
    status: s,
    chargers: [
      for (var i = 0; i < p.chargers.length; i++)
        Charger(
          id: 'c${i + 1}',
          p1: p.chargers[i],
          cat: ChargerConfig.autoCat(p.chargers[i]),
          idStatus: p.chargers[i] == Phase1Charger.unknown ? IdStatus.pending : IdStatus.ok,
          conn: i < p.knownConnectors.length ? List.of(p.knownConnectors[i]) : [],
        ),
    ],
  );

  // ---------- internals ----------
  void _adopt(Registration r) {
    state = r;
    _latest = r;
  }

  void _set(Registration r) {
    _adopt(r);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 800), () {
      flush().catchError((_) {});
    });
  }

  Future<void> flush() {
    _timer?.cancel();
    return ref
        .read(registrationRepoProvider)
        .save(_latest)
        .timeout(const Duration(seconds: 15));
  }

  /// Submit for the team's final check. true = saved on the server.
  Future<bool> submitNow() async {
    if (!ready(state) ||
        !{RegStatus.draft, RegStatus.corrections, RegStatus.p1Approved}
            .contains(state.status)) {
      return false;
    }
    final Registration before = state;
    _adopt(state.copyWith(status: RegStatus.finalReview, clearCorrection: true));
    try {
      await flush();
      return true;
    } catch (_) {
      _adopt(before);
      return false;
    }
  }

  /// Lets the guns code edit one charger.
  void editCharger(int i, Charger Function(Charger) f) => _chg(i, f);

  void _chg(int i, Charger Function(Charger) f) {
    if (i < 0 || i >= state.chargers.length) return;
    final l = List<Charger>.of(state.chargers);
    l[i] = withSyncedGuns(f(l[i]));
    _set(state.copyWith(chargers: l));
  }

  List<Photo> _photos(int ci) => ci < 0 ? state.parking : state.chargers[ci].photos;

  void _setPhotos(int ci, List<Photo> l) {
    if (ci < 0) {
      _set(state.copyWith(parking: l));
    } else {
      _chg(ci, (c) => c.copyWith(photos: l));
    }
  }

  // ---------- step 1 ----------
  void setName(String v) => _set(state.copyWith(name: v));

  void toggleVehicle(String v) {
    final s = Set<String>.of(state.vehicles);
    s.contains(v) ? s.remove(v) : s.add(v);
    _set(state.copyWith(vehicles: s));
  }

  void markDraft() {
    if (state.status == RegStatus.p1Review || state.status == RegStatus.p1Approved) {
      _set(state.copyWith(status: RegStatus.draft));
    }
  }

  // ---------- photos ----------
  void addPhoto(int ci, String path, [int? replaceIdx]) {
    final list = List<Photo>.of(_photos(ci));
    final p = Photo(path: path, state: PhotoState.uploading);
    int idx;
    if (replaceIdx != null && replaceIdx >= 0 && replaceIdx < list.length) {
      list[replaceIdx] = p;
      idx = replaceIdx;
    } else {
      list.add(p);
      idx = list.length - 1;
    }
    _setPhotos(ci, list);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (ci >= state.chargers.length) return;
      final cur = _photos(ci);
      if (idx >= cur.length || cur[idx].path != path || cur[idx].state != PhotoState.uploading) return;
      final n = List<Photo>.of(cur);
      n[idx] = Photo(
        path: path,
        state: ref.read(offlineProvider) ? PhotoState.failed : PhotoState.ok,
      );
      _setPhotos(ci, n);
    });
  }

  void removePhoto(int ci, int idx) {
    final l = List<Photo>.of(_photos(ci));
    if (idx < 0 || idx >= l.length) return;
    l.removeAt(idx);
    _setPhotos(ci, l);
  }

  void retryPhoto(int ci, int idx) {
    final l = _photos(ci);
    if (idx < 0 || idx >= l.length) return;
    addPhoto(ci, l[idx].path, idx);
  }

  // ---------- compatibility ----------
  void setCat(int i, ChargerCat cat) => _chg(i, (c) {
    final dcChanged = ChargerConfig.isDc(c.cat) != ChargerConfig.isDc(cat);
    return c.copyWith(
      cat: cat,
      clearPrice: true,
      idStatus: IdStatus.ok,
      conn: dcChanged ? <String>[] : null,
      otherConnector: dcChanged ? '' : null,
    );
  });

  void markUnknown(int i) => _chg(
      i,
          (c) => c.copyWith(
        clearCat: true,
        clearPrice: true,
        idStatus: IdStatus.pending,
        seen: false,
        conn: <String>[],
        otherConnector: '',
      ));

  void markSeen(int i) => _chg(i, (c) => c.copyWith(seen: true));

  void setOtherConnector(int i, String value) => _chg(i, (c) =>
  c.conn.contains('other') ? c.copyWith(otherConnector: value) : c);

  void toggleConnector(int i, String v) => _chg(i, (c) {
    if (v == 'idk') {
      return c.copyWith(conn: c.conn.contains('idk') ? <String>[] : ['idk'], otherConnector: '');
    }
    final isDc = ChargerConfig.isDc(c.cat) || (c.cat == null && c.p1 == Phase1Charger.dc);
    final cur = c.conn.where((e) => e != 'idk').toList();
    if (isDc) {
      cur.contains(v) ? cur.remove(v) : cur.add(v);
    } else {
      final wasSelected = cur.contains(v);
      cur.clear();
      if (!wasSelected) cur.add(v);
    }
    return c.copyWith(conn: cur, otherConnector: cur.contains('other') ? c.otherConnector : '');
  });

  // ---------- price / availability / amenities ----------
  void setPrice(int i, int v) => _chg(i, (c) => c.copyWith(price: v));

  void setAvailability(Availability a) => _set(state.copyWith(common: a));

  void setOverride(int i, Availability? a) =>
      _chg(i, (c) => a == null ? c.copyWith(clearOverride: true) : c.copyWith(override: a));

  void toggleAmenity(String v) {
    final s = Set<String>.of(state.amenities);
    s.contains(v) ? s.remove(v) : s.add(v);
    _set(state.copyWith(amenities: s));
  }

  // ---------- submit + admin (demo helpers, to be removed) ----------
  void submit() {
    if (!ready(state) || !{RegStatus.draft, RegStatus.corrections, RegStatus.p1Approved}.contains(state.status)) return;
    _set(state.copyWith(status: RegStatus.finalReview, clearCorrection: true));
  }

  void identifyPending() {
    final l = [
      for (final c in state.chargers)
        pending(c)
            ? c.copyWith(cat: ChargerCat.acWallbox, idStatus: IdStatus.identified, clearPrice: true)
            : c
    ];
    _set(state.copyWith(chargers: l));
  }

  void approveFinal() => _set(state.copyWith(
    status: RegStatus.verified,
    clearCorrection: true,
    chargers: [for (final c in state.chargers) c.copyWith(verification: 'verified')],
  ));

  void requestCorrection(String text) =>
      _set(state.copyWith(status: RegStatus.corrections, correction: text));

  void approvePhase1() => _set(state.copyWith(status: RegStatus.p1Approved));

  /// scenario: wallbox | socket | dc | unknown | commercial
  Future<void> reset(String scenario) async {
    final base = await ref.read(phase1RepoProvider).load();
    final p = switch (scenario) {
      'socket' => base.copyWith(chargers: [Phase1Charger.socket], knownConnectors: [[]]),
      'dc' => base.copyWith(chargers: [Phase1Charger.dc], knownConnectors: [[]]),
      'unknown' => base.copyWith(chargers: [Phase1Charger.unknown], knownConnectors: [[]]),
      'commercial' => base.copyWith(
        hostType: HostType.commercial,
        chargers: [Phase1Charger.wallbox, Phase1Charger.dc, Phase1Charger.unknown],
        knownConnectors: [[], [], []],
      ),
      _ => base,
    };
    ref.read(phase1Provider.notifier).state = p;
    _set(_fromPhase1(p, RegStatus.p1Review));
  }
}