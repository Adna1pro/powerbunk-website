import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/app_notification.dart';
import 'package:powerbunkhost/models/app_user.dart';
import 'package:powerbunkhost/widgets/manage_charger_sheet.dart';
import 'package:powerbunkhost/widgets/pb_confirm_dialog.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/p2/phase1_bridge.dart';
import 'dart:async';
import 'package:powerbunkhost/p2/phase2_host.dart';
import 'package:powerbunkhost/p2/features/phase2/data/firestore_registration_repository.dart';
import 'package:powerbunkhost/services/firestore_db.dart';
import 'package:powerbunkhost/models/home_data.dart';
import 'package:powerbunkhost/screens/charge_tab.dart';
import 'package:powerbunkhost/screens/host_tab.dart';
import 'package:powerbunkhost/screens/profile_screen.dart';
import 'package:powerbunkhost/screens/support_tab.dart';
import 'package:powerbunkhost/services/charger_repository.dart';
import 'package:powerbunkhost/services/user_repository.dart';
import 'package:powerbunkhost/state/onboarding_state.dart';
import 'package:powerbunkhost/widgets/charger_edit_sheet.dart';
import 'package:powerbunkhost/widgets/notifications_sheet.dart';
import 'package:powerbunkhost/screens/phone_login_page.dart';
import 'package:provider/provider.dart';
import 'package:powerbunkhost/services/support_launcher.dart';

/// The host's home after onboarding: Host / Charge / Support tabs.
/// Owns the live Firestore streams and passes the data down to the tabs.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final String _uid;
  late final ChargerRepository _repo;
  late final UserRepository _users;
  late final Stream<List<Charger>> _chargers;
  late final Stream<AppUser?> _user;
  late final Stream<List<AppNotification>> _notifs;

  /// Host tab "show on map" sends a charger id here; the Charge tab listens.
  final ValueNotifier<String?> _focus = ValueNotifier<String?>(null);

  List<AppNotification> _latestNotifs = const [];
  List<Charger> _lastChargers = const [];
  String _lastFirst = '';
  StreamSubscription<List<Charger>>? _stageSub;
  final Set<String> _announcing = {};
  String _lastPhone = '';

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    _repo = context.read<ChargerRepository>();
    SupportLauncher.open = _openSupport;
    _users = context.read<UserRepository>();
    // Streams are created once here, never inside build().
    if (_uid.isEmpty) {
      _chargers = const Stream<List<Charger>>.empty();
      _user = const Stream<AppUser?>.empty();
      _notifs = const Stream<List<AppNotification>>.empty();
    } else {
      _chargers = _repo.watchChargers(_uid);
      _user = _users.watchUser(_uid);
      _notifs = _users.watchNotifications(_uid);
      _stageSub = _repo.watchChargers(_uid).listen(
        _checkStages,
        onError: (Object e) => debugPrint('Stage watch failed: $e'),
      );
    }
  }

  @override
  void dispose() {
    if (SupportLauncher.open == _openSupport) SupportLauncher.open = null;
    _stageSub?.cancel();
    _focus.dispose();
    super.dispose();
  }

  /// Listing a charger needs a verified phone number (asked only now).
  Future<void> _add() async {
    final bool ok = await requirePhone(
      context,
      reason: 'To host a charger, verify your mobile number. '
          'Drivers and our team use it to reach you.',
    );
    if (ok && mounted) context.read<OnboardingState>().startAddCharger();
  }

  void _toMap() => context.read<OnboardingState>().setTab(HomeTab.charge);
  void _checkStages(List<Charger> list) {
    for (final c in list) {
      final String id = '${c.id}|${c.stage.name}';
      if (!_announcing.add(id)) continue;
      _repo.announceStage(_uid, c).catchError((Object e) {
        debugPrint('Announcing stage failed: $e');
      }).whenComplete(() => _announcing.remove(id));
    }
  }

  void _openDetails(Charger c) => Phase2Host.open(
    Navigator.of(context),
    data: phase1DataFor(c, _lastPhone),
    registration: FirestoreRegistrationRepository(
      powerbunkDb()
          .collection('users')
          .doc(_uid)
          .collection('chargers')
          .doc(c.id),
    ),
  );
  /// Support is a normal page now, not a tab. Opened from Profile and from
  /// the PB logo on Charge.
  void _openSupport() {
    if (!mounted) return;
    final HomeData data = HomeData(
      chargers: _lastChargers,
      loading: false,
      hasError: false,
      firstName: _lastFirst,
      profileIncomplete: false,
      notifCount: _latestNotifs.length,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: PbColors.white,
          appBar: AppBar(
            backgroundColor: PbColors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: PbColors.ink),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: SupportTab(data: data, onProfile: _openProfile),
        ),
      ),
    );
  }
  void _openProfile() => openProfile(context);

  void _showOnMap(Charger c) {
    context.read<OnboardingState>().setTab(HomeTab.charge);
    _focus.value = null; // so the same charger can be chosen twice in a row
    _focus.value = c.id;
  }

  void _openNotifications() {
    if (_uid.isEmpty) return;
    showNotificationsSheet(
      context,
      stream: _users.watchNotifications(_uid),
      initial: _latestNotifs,
      onDismiss: (id) {
        _users.deleteNotification(_uid, id).catchError((Object e) {
          debugPrint('Deleting notification failed: $e');
        });
      },
      onTap: _onNotificationTap,
    );
  }

  void _onNotificationTap(AppNotification n) {
    if (!mounted) return;
    if (n.type == NotifType.completeProfile) {
      _openProfile();
      return;
    }
    Charger? c;
    for (final x in _lastChargers) {
      if (x.id == n.chargerId) c = x;
    }
    if (c == null) return;
    switch (n.type) {
      case NotifType.chargerApproved:
        _openDetails(c);
      case NotifType.chargerLive:
        _showOnMap(c);
      default:
        _edit(c);
    }
  }

  Future<void> _edit(Charger c) async {
    final String first = _lastFirst;
    // What the automatic name would be (used as the field's hint).
    final String auto = Charger(
      id: c.id,
      kind: c.kind,
      property: c.property,
      lat: c.lat,
      lng: c.lng,
      addressTitle: c.addressTitle,
      addressSubtitle: c.addressSubtitle,
      locality: c.locality,
      seq: c.seq,
    ).displayName(first);

    final String? result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PbColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(PbRadii.sheetTop)),
      ),
      builder: (_) => ChargerEditSheet(
        charger: c,
        initial: c.customName ?? '',
        hint: auto,
        onSave: (text) => _repo.setCustomName(_uid, c.id, text),
        onDelete: () => _repo.deleteCharger(_uid, c.id),
      ),
    );
    if (!mounted) return;
    if (result == 'edit') {
      // Re-runs property > facility > location, filled in with this charger.
      context.read<OnboardingState>().startEditCharger(c);
    } else if (result == 'manage') {
      _manage(c);
    } else if (result == 'deleted') {
      _toast('Charger deleted.');
    }
  }

  Future<void> _manage(Charger c) async {
    final String? r = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PbColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(PbRadii.sheetTop)),
      ),
      builder: (_) => ManageChargerSheet(
        charger: c,
        name: c.displayName(_lastFirst),
        repo: _repo,
        uid: _uid,
      ),
    );
    if (!mounted || r != 'details') return;
    final bool ok = await showPbConfirm(
      context,
      title: 'Change charger details?',
      message: 'When you submit, your charger goes back to final check. '
          'Drivers will not see it until the team verifies it again.',
      confirmLabel: 'Continue',
    );
    if (ok && mounted) _openDetails(c);
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: PbColors.indigo,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          content: Text(
            text,
            style: const TextStyle(
              fontFamily: PbText.family,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: PbColors.cream,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final HomeTab tab =
        context.select<OnboardingState, HomeTab>((s) => s.tab);

    // No bottom bar: the map is home. Host opens from Profile (or as the
    // start screen, if chosen there); Android back on Host returns to the map.
    return PopScope(
      canPop: tab != HomeTab.host,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toMap();
      },
      child: Scaffold(
      backgroundColor: PbColors.cream,
      body: StreamBuilder<AppUser?>(
        stream: _user,
        builder: (context, userSnap) {
          final AppUser? u = userSnap.data;
          _lastFirst = u?.firstName ?? '';
          _lastPhone = u?.phone ?? '';
          final bool profileIncomplete = u != null && !u.isProfileComplete;

          return StreamBuilder<List<Charger>>(
            stream: _chargers,
            builder: (context, snap) {
              final List<Charger> list = snap.data ?? const [];
              _lastChargers = list;
              final bool loading = !snap.hasData &&
                  snap.connectionState == ConnectionState.waiting;

              return StreamBuilder<List<AppNotification>>(
                stream: _notifs,
                builder: (context, nSnap) {
                  _latestNotifs = nSnap.data ?? const [];

                  final HomeData data = HomeData(
                    chargers: list,
                    loading: loading,
                    hasError: snap.hasError,
                    firstName: _lastFirst,
                    profileIncomplete: profileIncomplete,
                    notifCount: _latestNotifs.length,
                  );

                  return IndexedStack(
                    index: tab.index.clamp(0, 1),
                    children: [
                      HostTab(
                        data: data,
                        onAdd: _add,
                        onEdit: _edit,
                        onDetails: _openDetails,
                        onShowOnMap: _showOnMap,
                        onBell: _openNotifications,
                        onProfile: _openProfile,
                        onMap: _toMap,
                      ),
                      ChargeTab(
                        data: data,
                        focus: _focus,
                        onAdd: _add,
                        onEdit: _edit,
                        onBell: _openNotifications,
                        onProfile: _openProfile,
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    ),
    );
  }
}
