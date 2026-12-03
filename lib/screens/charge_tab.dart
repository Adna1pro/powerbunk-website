import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:powerbunkhost/models/saved_charger.dart';
import 'package:powerbunkhost/services/report_repository.dart';
import 'package:powerbunkhost/services/saved_repository.dart';
import 'package:powerbunkhost/widgets/report_sheet.dart';
import 'package:powerbunkhost/widgets/save_tag_sheet.dart';
import 'package:powerbunkhost/widgets/saved_widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:powerbunkhost/services/routes_service.dart';
import 'package:powerbunkhost/services/search_history.dart';
import 'package:powerbunkhost/widgets/about_sheet.dart';
import 'package:powerbunkhost/widgets/compass_icon.dart';
import 'package:powerbunkhost/widgets/map_controls.dart';
import 'package:powerbunkhost/widgets/me_marker.dart';
import 'package:powerbunkhost/widgets/pb_logo_mark.dart';
import 'package:powerbunkhost/widgets/route_card.dart';
import 'package:powerbunkhost/widgets/station_card.dart';
import 'package:powerbunkhost/widgets/station_pin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/models/home_data.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/services/location_service.dart';
import 'package:powerbunkhost/services/places_service.dart';
import 'package:powerbunkhost/services/station_index.dart';
import 'package:powerbunkhost/widgets/charger_status_badge.dart';
import 'package:powerbunkhost/widgets/pb_badged.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// How the camera follows me.
/// free = I move the map myself, centered = stay on my dot,
/// heading = stay on my dot and turn the map with the phone.
enum _Follow { free, centered, heading }

/// One row in the search drop-down: either one of my chargers or a Google place.
class _Hit {
  const _Hit({
    required this.title,
    required this.subtitle,
    this.charger,
    this.place,
  });

  final String title;
  final String subtitle;
  final Charger? charger;
  final PlaceSuggestion? place;
}

/// The place or charger the host chose from search (shown in a card).
class _Picked {
  const _Picked({
    required this.title,
    required this.subtitle,
    required this.pos,
    this.chargerId,
  });

  final String title;
  final String subtitle;
  final LatLng pos;
  final String? chargerId;
}

/// One row of the "Chargers nearby" list: my charger OR a public station.
class _Near {
  const _Near(this.km, {this.charger, this.hit});

  final double km;
  final Charger? charger;
  final StationHit? hit;
}

/// A bubble that stands for [count] stations close together.
class _Cluster {
  const _Cluster(this.pos, this.count);

  final LatLng pos;
  final int count;
}

String _fmtKm(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${km.round()} km';
}

/// Charge tab: full-screen map with the host's chargers and the public
/// stations in the visible area (from StationIndex), a floating search bar
/// (typing, recent searches, voice), map controls (layers, compass / north
/// lock, locate), a draggable "Chargers nearby" sheet sorted nearest to
/// farthest, and in-app driving routes.
class ChargeTab extends StatefulWidget {
  const ChargeTab({
    super.key,
    required this.data,
    required this.focus,
    required this.onAdd,
    required this.onEdit,
    required this.onBell,
    required this.onProfile,
  });

  final HomeData data;

  /// Set to a charger id (from the Host tab) to fly the map to that charger.
  final ValueListenable<String?> focus;
  final VoidCallback onAdd;
  final void Function(Charger) onEdit;
  final VoidCallback onBell;
  final VoidCallback onProfile;

  @override
  State<ChargeTab> createState() => _ChargeTabState();
}

class _ChargeTabState extends State<ChargeTab> {
  static const LatLng _fallback = LatLng(13.0002, 80.2668); // Chennai
  static const double _locateZoom = 17.5;

  /// Only used for the first zoom level (frames about 5 km around me).
  static const double _radiusKm = 5;

  /// Rows in the Chargers sheet, and pins drawn on the map.
  static const int _listLimit = 50;
  static const int _pinCap = 200;

  /// Below this zoom, close stations merge into numbered bubbles.
  static const double _clusterBelowZoom = 11;

  final PlacesService _places = PlacesService();
  final RoutesService _routes = RoutesService();
  final LocationService _loc = LocationService();
  final SearchHistory _history = SearchHistory();
  final SpeechToText _speech = SpeechToText();
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ValueNotifier<double> _extent = ValueNotifier<double>(0.40);
  final ValueNotifier<double> _bearing = ValueNotifier<double>(0);
  late final StationIndex _index;
  late final SavedRepository _savedRepo;
  late final ReportRepository _reportRepo;
  StreamSubscription<List<SavedCharger>>? _savedSub;
  Map<String, SavedCharger> _saved = const {};
  bool _showSaved = false;

  GoogleMapController? _map;
  CameraPosition _cam = const CameraPosition(target: _fallback, zoom: 13);
  LatLng? _me;
  bool _located = false; // first location attempt finished
  bool _framed = false; // camera already fitted to the 5 km circle
  Timer? _debounce;
  Timer? _padTimer;
  List<PlaceSuggestion> _matches = const [];
  List<String> _recents = const [];
  String? _session;
  int _seq = 0;
  bool _searching = false;
  String? _selectedId;
  _Picked? _picked;

  // Driving route (in-app).
  RouteResult? _route;
  LatLng? _routeTo; // not null = a route is loading or shown
  String? _routeTitle;
  bool _routeLoading = false;
  int _routeSeq = 0;

  // Public stations in the visible map area.
  List<StationHit> _stations = const [];
  bool _stationsLoading = true;
  bool _stationsError = false;
  int _stationSeq = 0;
  LatLngBounds? _bounds; // what the map shows right now
  Timer? _idleTimer;
  LatLng? _origin; // centre of the last station search
  bool _originIsMe = false;
  StationHit? _pickedStation;
  BitmapDescriptor? _stationIcon;
  List<_Cluster> _clusters = const [];
  Set<String> _inCluster = const {};
  final Map<int, BitmapDescriptor> _clusterIcons = {};

  // Voice search.
  bool _listening = false;
  bool _speechReady = false;
  String? _localeId;

  MapType _mapType = MapType.normal;
  bool _traffic = false;

  /// Map padding (bottom) so Google's logo stays above the sheet.
  double? _padBottom;

  // Live sensors.
  StreamSubscription<Position>? _posSub;
  StreamSubscription<CompassEvent>? _compassSub;
  bool _sensorsOn = false;
  double? _heading; // smoothed phone heading, 0..360
  double _sx = 0, _sy = 0;
  DateTime _lastTick = DateTime.fromMillisecondsSinceEpoch(0);

  _Follow _follow = _Follow.free;
  bool _northLock = false;

  BitmapDescriptor? _dotIcon;
  BitmapDescriptor? _beamIcon;

  @override
  void initState() {
    super.initState();
    _index = context.read<StationIndex>();
    _index.revision.addListener(_onIndexChanged);
    _savedRepo = context.read<SavedRepository>();
    _reportRepo = context.read<ReportRepository>();
    _savedSub = _savedRepo.watch().listen(
          (list) {
        if (!mounted) return;
        setState(() => _saved = {for (final s in list) s.stationId: s});
      },
      onError: (Object e) => debugPrint('[saved] $e'),
    );
    widget.focus.addListener(_onFocus);
    _searchFocus.addListener(_onSearchFocus);
    _history.load().then((r) {
      if (mounted) setState(() => _recents = r);
    });
    buildMeMarkerIcon(beam: false).then((i) {
      if (mounted) setState(() => _dotIcon = i);
    });
    buildMeMarkerIcon(beam: true).then((i) {
      if (mounted) setState(() => _beamIcon = i);
    });
    buildStationPinIcon().then((i) {
      if (mounted) setState(() => _stationIcon = i);
    });
    _locate().then(_afterFirstLocate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hidden tabs in the IndexedStack get TickerMode false: stop sensors.
    if (TickerMode.valuesOf(context).enabled) {
      _startSensors();
    } else {
      _stopSensors();
    }
  }

  @override
  void dispose() {
    widget.focus.removeListener(_onFocus);
    _searchFocus.removeListener(_onSearchFocus);
    _stopSensors();
    _savedSub?.cancel();
    _idleTimer?.cancel();
    _index.revision.removeListener(_onIndexChanged);
    _speech.cancel();
    _debounce?.cancel();
    _padTimer?.cancel();
    _search.dispose();
    _searchFocus.dispose();
    _extent.dispose();
    _bearing.dispose();
    super.dispose();
  }

  void _onSearchFocus() {
    if (mounted) setState(() {});
  }

  // ---------- sensors ----------

  void _startSensors() {
    if (_sensorsOn) return;
    _sensorsOn = true;
    _compassSub = FlutterCompass.events?.listen(_onCompass, onError: (_) {});
    if (_me != null) _startPosition();
  }

  void _stopSensors() {
    _sensorsOn = false;
    _compassSub?.cancel();
    _compassSub = null;
    _posSub?.cancel();
    _posSub = null;
  }

  void _startPosition() {
    _posSub?.cancel();
    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).listen((p) {
      if (!mounted) return;
      setState(() => _me = LatLng(p.latitude, p.longitude));
      _followCamera();
    }, onError: (_) {});
  }

  double _diff(double a, double b) => (((a - b + 540) % 360) - 180).abs();

  void _onCompass(CompassEvent e) {
    final double? h = e.heading;
    if (h == null) return;
    final double r = h * math.pi / 180;
    if (_heading == null) {
      _sx = math.sin(r);
      _sy = math.cos(r);
    } else {
      _sx = _sx * 0.75 + math.sin(r) * 0.25;
      _sy = _sy * 0.75 + math.cos(r) * 0.25;
    }
    final double d = (math.atan2(_sx, _sy) * 180 / math.pi + 360) % 360;
    final double? prev = _heading;
    _heading = d;

    final DateTime now = DateTime.now();
    if (prev != null && now.difference(_lastTick).inMilliseconds < 100) return;
    if (prev != null && _diff(prev, d) < 3) return;
    _lastTick = now;

    if (_follow == _Follow.heading) _followCamera();
    if (mounted && _me != null) setState(() {});
  }

  /// Keeps the camera on my dot (and turned to my heading in heading mode).
  void _followCamera() {
    final GoogleMapController? m = _map;
    final LatLng? me = _me;
    if (m == null || me == null || _follow == _Follow.free) return;
    double bearing = 0;
    if (!_northLock) {
      bearing = (_follow == _Follow.heading && _heading != null)
          ? _heading!
          : _cam.bearing;
    }
    m.moveCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: me, zoom: _cam.zoom, bearing: bearing),
    ));
  }

  // ---------- location + camera ----------

  Future<LocationResult> _locate() async {
    final LocationResult r = await _loc.locate();
    if (mounted && r.position != null) {
      setState(() => _me = r.position);
      if (_sensorsOn) _startPosition();
    }
    return r;
  }

  /// Runs once, right after the app asks for my location:
  /// frames the 5 km circle and loads the stations around it.
  /// Without a location, it uses central Chennai instead.
  Future<void> _afterFirstLocate(LocationResult r) async {
    if (!mounted) return;
    if (r.position == null) _explain(r.issue);
    _located = true;
    _frameIfReady();
    _loadStations(r.position ?? _fallback, isMe: r.position != null);
  }

  bool _valid(Charger c) => !(c.lat == 0 && c.lng == 0);

  void _frameIfReady() {
    if (_framed || _map == null || !_located) return;
    _frame(_me ?? _fallback);
  }

  /// Zooms the map so the whole 5 km circle around [c] is visible.
  Future<void> _frame(LatLng c) async {
    final GoogleMapController? m = _map;
    if (m == null) return;
    const double dLat = _radiusKm / 111.0;
    final double dLng =
        _radiusKm / (111.0 * math.cos(c.latitude * math.pi / 180));
    try {
      await m.animateCamera(CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(c.latitude - dLat, c.longitude - dLng),
          northeast: LatLng(c.latitude + dLat, c.longitude + dLng),
        ),
        24,
      ));
      _framed = true;
    } catch (_) {}
  }

  /// Zooms the map to show a whole list of points (used for routes).
  Future<void> _fitPoints(List<LatLng> pts) async {
    final GoogleMapController? m = _map;
    if (m == null || pts.length < 2) return;
    double minLat = pts.first.latitude, maxLat = minLat;
    double minLng = pts.first.longitude, maxLng = minLng;
    for (final LatLng p in pts) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    if (minLat == maxLat && minLng == maxLng) return;
    try {
      await m.animateCamera(CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        70,
      ));
    } catch (_) {}
  }

  // ---------- stations ----------

  /// Shows stations for the area around [center]. The data is already in
  /// memory (StationIndex), so this only waits for the first download.
  Future<void> _loadStations(LatLng center, {required bool isMe}) async {
    final int mine = ++_stationSeq;
    setState(() {
      _stationsLoading = true;
      _stationsError = false;
      _origin = center;
      _originIsMe = isMe;
    });
    try {
      await _index.init();
      if (!_index.isReady) await _index.refresh(); // retry the network
      if (!mounted || mine != _stationSeq) return;
      if (!_index.isReady) throw 'no station data';
      await _refreshVisible();
    } catch (e) {
      debugPrint('[stations] load failed: $e');
      if (!mounted || mine != _stationSeq) return;
      setState(() {
        _stationsLoading = false;
        _stationsError = true;
      });
    }
  }

  void _onIndexChanged() => _refreshVisible();

  /// Reads the visible map box and lists every station inside it,
  /// nearest to the map centre first.
  Future<void> _refreshVisible() async {
    final GoogleMapController? m = _map;
    if (!_index.isReady || m == null) return;
    final LatLngBounds b;
    try {
      b = await m.getVisibleRegion();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final LatLng c = _cam.target;
    final List<StationHit> hits = _index.nearest(
      c.latitude,
      c.longitude,
      limit: 1000000,
      south: b.southwest.latitude,
      west: b.southwest.longitude,
      north: b.northeast.latitude,
      east: b.northeast.longitude,
    );
    final LatLng? me = _me;
    setState(() {
      _bounds = b;
      _stations = hits;
      _origin = c;
      _originIsMe = me != null &&
          Geolocator.distanceBetween(
              me.latitude, me.longitude, c.latitude, c.longitude) <
              300;
      _stationsLoading = false;
      _stationsError = false;
    });
    _rebuildClusters();
  }

  /// Groups close stations into bubbles when the map is zoomed far out.
  /// The map is cut into squares about 48 px wide; 2+ stations in one
  /// square become one numbered bubble.
  Future<void> _rebuildClusters() async {
    final bool on = _cam.zoom < _clusterBelowZoom && _stations.length > 1;
    if (!on) {
      if (_clusters.isNotEmpty && mounted) {
        setState(() {
          _clusters = const [];
          _inCluster = const {};
        });
      }
      return;
    }
    final double lngCell = 48 * 360 / (256 * math.pow(2, _cam.zoom));
    final double latCell =
        lngCell * math.cos(_cam.target.latitude * math.pi / 180);
    final Map<String, List<StationHit>> cells = {};
    for (final StationHit h in _stations) {
      final String key = '${(h.station.lng / lngCell).floor()}_'
          '${(h.station.lat / latCell).floor()}';
      (cells[key] ??= []).add(h);
    }
    final List<_Cluster> out = [];
    final Set<String> ids = {};
    for (final List<StationHit> g in cells.values) {
      if (g.length < 2) continue;
      double lat = 0, lng = 0;
      for (final StationHit h in g) {
        lat += h.station.lat;
        lng += h.station.lng;
        ids.add(h.station.id);
      }
      out.add(_Cluster(LatLng(lat / g.length, lng / g.length), g.length));
    }
    for (final _Cluster c in out) {
      _clusterIcons[c.count] ??= await buildClusterIcon(c.count);
    }
    if (!mounted) return;
    setState(() {
      _clusters = out;
      _inCluster = ids;
    });
  }

  /// The map stopped moving: wait a moment, then refresh the visible list.
  void _onIdle() {
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(milliseconds: 250), _refreshVisible);
  }

  void _pickStation(StationHit h, {bool move = false}) {
    if (_routeTo != null) _clearRoute(); // a new station closes the route
    setState(() {
      _pickedStation = h;
      _picked = null;
      _selectedId = h.station.id;
      if (move) _follow = _Follow.free;
    });
    if (move) {
      _map?.animateCamera(CameraUpdate.newLatLngZoom(
        LatLng(h.station.lat, h.station.lng),
        math.max(_cam.zoom, 14.5),
      ));
    }
  }

  List<_Near> _nearItems() {
    final LatLng? o = _origin;
    if (o == null) return const [];
    final LatLngBounds? b = _bounds;
    final List<_Near> items = [];
    for (final Charger c in widget.data.chargers) {
      if (!_valid(c)) continue;
      if (b != null &&
          (c.lat < b.southwest.latitude ||
              c.lat > b.northeast.latitude ||
              c.lng < b.southwest.longitude ||
              c.lng > b.northeast.longitude)) {
        continue;
      }
      final double km =
          Geolocator.distanceBetween(o.latitude, o.longitude, c.lat, c.lng) /
              1000;
      items.add(_Near(km, charger: c));
    }
    for (final StationHit h in _stations.take(_listLimit)) {
      items.add(_Near(h.km, hit: h));
    }
    items.sort((a, b) => a.km.compareTo(b.km));
    return items;
  }

  /// Locate button, like Google Maps:
  /// 1st tap = go to me, 2nd = follow phone direction, 3rd = back to north-up.
  Future<void> _onLocate() async {
    if (_me == null) {
      final LocationResult r = await _locate();
      if (!mounted) return;
      if (r.position == null) {
        _explain(r.issue);
        return;
      }
    }
    final LatLng me = _me!;
    switch (_follow) {
      case _Follow.free:
        setState(() => _follow = _Follow.centered);
        // If the list was showing another area, bring it back to me.
        if (!_originIsMe) _loadStations(me, isMe: true);
        await _map?.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(
            target: me,
            zoom: _locateZoom,
            bearing: _northLock ? 0 : _cam.bearing,
          ),
        ));
        break;
      case _Follow.centered:
        if (_northLock) {
          _snack('North lock is on. Tap the compass to unlock.');
          return;
        }
        if (_heading == null) {
          _snack("This phone's compass isn't available.");
          return;
        }
        setState(() => _follow = _Follow.heading);
        await _map?.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(target: me, zoom: _locateZoom, bearing: _heading!),
        ));
        break;
      case _Follow.heading:
        setState(() => _follow = _Follow.centered);
        await _map?.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(target: me, zoom: _locateZoom, bearing: 0),
        ));
        break;
    }
  }

  /// Compass button: lock the map to north, or unlock it.
  Future<void> _toggleNorthLock() async {
    if (_northLock) {
      setState(() => _northLock = false);
      return;
    }
    setState(() {
      _northLock = true;
      if (_follow == _Follow.heading) _follow = _Follow.centered;
    });
    await _map?.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _cam.target, zoom: _cam.zoom),
    ));
  }

  /// I moved the map with my fingers: stop following.
  void _dropFollow() {
    if (_follow != _Follow.free) setState(() => _follow = _Follow.free);
  }

  void _snack(String text, {String? label, VoidCallback? onTap}) {
    if (!mounted) return;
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
              color: PbColors.white,
            ),
          ),
          action: label == null
              ? null
              : SnackBarAction(
            label: label,
            textColor: PbColors.orangeTint,
            onPressed: onTap ?? () {},
          ),
        ),
      );
  }

  void _explain(LocationIssue issue) {
    switch (issue) {
      case LocationIssue.servicesOff:
        _snack('Location is off, so we show chargers around central Chennai.',
            label: 'Turn on', onTap: _loc.openLocationSettings);
        break;
      case LocationIssue.denied:
        _snack('Allow location to see chargers near you.',
            label: 'Allow', onTap: _onLocate);
        break;
      case LocationIssue.deniedForever:
        _snack('Location is blocked for Powerbunk. Allow it in Settings.',
            label: 'Settings', onTap: _loc.openAppSettings);
        break;
      case LocationIssue.unavailable:
        _snack("Couldn't find your location. Showing central Chennai.",
            label: 'Retry', onTap: _onLocate);
        break;
      case LocationIssue.none:
        break;
    }
  }

  void _openLayers() {
    showMapLayersSheet(
      context,
      type: _mapType,
      traffic: _traffic,
      onType: (t) => setState(() => _mapType = t),
      onTraffic: (v) => setState(() => _traffic = v),
    );
  }

  void _onFocus() {
    final String? id = widget.focus.value;
    if (id == null) return;
    for (final c in widget.data.chargers) {
      if (c.id == id) {
        _focusCharger(c);
        return;
      }
    }
  }

  void _focusCharger(Charger c) {
    if (!_valid(c)) return;
    setState(() {
      _selectedId = c.id;
      _pickedStation = null;
      _follow = _Follow.free;
    });
    final GoogleMapController? m = _map;
    if (m == null) return;
    m.animateCamera(CameraUpdate.newLatLngZoom(LatLng(c.lat, c.lng), 16));
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      m.showMarkerInfoWindow(MarkerId(c.id)).catchError((Object _) {});
    });
  }

  String? _distanceTo(LatLng p) {
    final LatLng? me = _me;
    if (me == null) return null;
    final double km = Geolocator.distanceBetween(
        me.latitude, me.longitude, p.latitude, p.longitude) /
        1000;
    return _fmtKm(km);
  }

  // ---------- routes ----------

  /// Draws the driving route from my location to [to] on the map.
  /// If Google can't give a route, it opens the Google Maps app instead.
  Future<void> _startRoute(LatLng to, String title) async {
    if (_me == null) {
      final LocationResult r = await _locate();
      if (!mounted) return;
      if (r.position == null) {
        _explain(r.issue);
        return;
      }
    }
    final LatLng from = _me!;
    final int mine = ++_routeSeq;
    setState(() {
      _routeLoading = true;
      _route = null;
      _routeTo = to;
      _routeTitle = title;
      _follow = _Follow.free;
    });
    try {
      final RouteResult r = await _routes.drive(from, to);
      if (!mounted || mine != _routeSeq) return;
      setState(() {
        _route = r;
        _routeLoading = false;
      });
      _fitPoints(r.points);
    } catch (e) {
      debugPrint('[route] failed: $e');
      if (!mounted || mine != _routeSeq) return;
      setState(() {
        _routeLoading = false;
        _routeTo = null;
      });
      _snack("Couldn't draw the route here. Opening Google Maps instead.");
      _openInMaps(to);
    }
  }

  void _clearRoute() {
    _routeSeq++;
    setState(() {
      _route = null;
      _routeTo = null;
      _routeLoading = false;
    });
  }

  /// Opens the Google Maps app with turn-by-turn directions.
  Future<void> _openInMaps(LatLng to) async {
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=${to.latitude},${to.longitude}&travelmode=driving',
    );
    bool ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) _snack("Couldn't open Google Maps.");
  }

  // ---------- save, share, report ----------

  Future<void> _saveStation(Station s) async {
    final SavedCharger? cur = _saved[s.id];
    final SaveChoice? c = await showSaveTagSheet(
      context,
      stationName: s.name,
      saved: cur != null,
      tag: cur?.tag,
      label: cur?.label ?? '',
    );
    if (c == null || !mounted) return;
    try {
      if (c.remove) {
        await _savedRepo.remove(s.id);
        _snack('Removed from saved.');
      } else if (cur == null) {
        await _savedRepo.save(s, tag: c.tag, label: c.label);
        _snack('Saved.');
      } else {
        await _savedRepo.setTag(s.id, tag: c.tag, label: c.label);
        _snack('Updated.');
      }
    } catch (e) {
      debugPrint('[saved] write failed: $e');
      _snack("Couldn't save. Please try again.");
    }
  }

  Future<void> _shareStation(Station s) async {
    final String link =
        'https://www.google.com/maps/search/?api=1&query=${s.lat},${s.lng}';
    final String text = '${s.name}\n'
        '${s.address.isEmpty ? '' : '${s.address}\n'}'
        '$link\nFound on Powerbunk';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: s.name));
    } catch (e) {
      debugPrint('[share] failed: $e');
      _snack("Couldn't open sharing.");
    }
  }

  Future<void> _reportStation(Station s) async {
    final ReportChoice? c = await showReportSheet(context, stationName: s.name);
    if (c == null || !mounted) return;
    try {
      await _reportRepo.submit(station: s, reason: c.reason, note: c.note);
      _snack('Thanks. We will look into it.');
    } on AlreadyReportedException {
      _snack('You already reported this charger. Thank you.');
    } catch (e) {
      debugPrint('[report] failed: $e');
      _snack("Couldn't send the report. Please try again.");
    }
  }

  /// Opens a saved station: looks it up in the station list, then shows its
  /// card. If it is no longer in the list, offers to remove it.
  Future<void> _openSaved(SavedCharger s) async {
    final Station? st = _index.byId(s.stationId);
    if (st == null) {
      _snack('That charger is no longer listed.',
          label: 'Remove', onTap: () => _savedRepo.remove(s.stationId));
      return;
    }
    final double km = Geolocator.distanceBetween(
        _cam.target.latitude, _cam.target.longitude, st.lat, st.lng) /
        1000;
    _pickStation(StationHit(st, km), move: true);
  }

  List<Widget> _savedRows() {
    final List<SavedCharger> list = _saved.values.toList()
      ..sort((a, b) => (b.savedAt ?? DateTime.now())
          .compareTo(a.savedAt ?? DateTime.now()));
    if (list.isEmpty) {
      return const [
        SizedBox(height: 16),
        Text('Nothing saved yet',
            textAlign: TextAlign.center, style: PbText.cardTitle),
        SizedBox(height: 6),
        Text(
          'Tap a station on the map, then tap Save to keep it here.',
          textAlign: TextAlign.center,
          style: PbText.body,
        ),
        SizedBox(height: 20),
      ];
    }
    final List<Widget> rows = [];
    for (final SavedCharger s in list) {
      rows.add(SavedRow(
        saved: s,
        distance: _distanceTo(LatLng(s.lat, s.lng)),
        onTap: () => _openSaved(s),
      ));
      rows.add(const SizedBox(height: 12));
    }
    return rows;
  }

  // ---------- search ----------

  void _onQuery(String v) {
    _debounce?.cancel();
    final String q = v.trim();
    if (q.length < 3) {
      _seq++;
      setState(() {
        _matches = const [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 350), () => _run(q));
  }

  Future<void> _run(String q) async {
    final int mine = ++_seq;
    try {
      final List<PlaceSuggestion> r = await _places.autocomplete(
        q,
        session: _session ??= _places.newSession(),
        near: _me ?? _fallback,
      );
      if (!mounted || mine != _seq) return;
      setState(() {
        _matches = r;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || mine != _seq) return;
      setState(() {
        _matches = const [];
        _searching = false;
      });
    }
  }

  /// My own chargers that match every word of the query (instant, no network).
  List<_Hit> _ownHits(String q) {
    if (q.isEmpty) return const [];
    final List<String> words = q.split(RegExp(r'\s+'));
    final List<_Hit> out = [];
    for (final Charger c in widget.data.chargers) {
      if (!_valid(c)) continue;
      final String name = c.displayName(widget.data.firstName);
      final String hay =
      '$name ${c.addressTitle} ${c.addressSubtitle} ${c.locality}'
          .toLowerCase();
      if (words.every(hay.contains)) {
        out.add(_Hit(
          title: name,
          subtitle: c.addressTitle.isNotEmpty ? c.addressTitle : c.locality,
          charger: c,
        ));
      }
      if (out.length == 3) break;
    }
    return out;
  }

  void _remember(String text) {
    _history.add(text).then((r) {
      if (mounted) setState(() => _recents = r);
    });
  }

  void _closeSearch() {
    _debounce?.cancel();
    _seq++;
    _routeSeq++; // a new search ends any route on the map
    _search.clear();
    _searchFocus.unfocus();
    setState(() {
      _matches = const [];
      _searching = false;
      _follow = _Follow.free;
      _route = null;
      _routeTo = null;
      _routeLoading = false;
    });
  }

  Future<void> _pickHit(_Hit h) async {
    final Charger? c = h.charger;
    if (c != null) {
      _remember(h.title);
      _closeSearch();
      setState(() {
        _pickedStation = null;
        _picked = _Picked(
          title: h.title,
          subtitle: h.subtitle,
          pos: LatLng(c.lat, c.lng),
          chargerId: c.id,
        );
      });
      _focusCharger(c);
      return;
    }
    final PlaceSuggestion p = h.place!;
    final String session = _session ?? _places.newSession();
    _session = null;
    _remember(p.primary);
    _closeSearch();
    try {
      final LatLng pos = await _places.placeLatLng(p.placeId, session);
      if (!mounted) return;
      setState(() {
        _pickedStation = null;
        _picked = _Picked(
          title: p.primary,
          subtitle: p.secondary,
          pos: pos,
        );
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(pos, 16));
    } catch (_) {
      _snack("Couldn't load that address.");
    }
  }

  void _useRecent(String text) {
    _search.text = text;
    _search.selection = TextSelection.collapsed(offset: text.length);
    _searchFocus.requestFocus();
    _onQuery(text);
  }

  // ---------- voice ----------

  Future<void> _toggleVoice() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: (e) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!_speechReady) {
        _snack(
          "Voice search isn't available. Allow the microphone in Settings.",
          label: 'Settings',
          onTap: _loc.openAppSettings,
        );
        return;
      }
      try {
        final locales = await _speech.locales();
        final bool hasIndia =
        locales.any((l) => l.localeId.replaceAll('-', '_') == 'en_IN');
        _localeId = hasIndia ? 'en_IN' : null; // null = phone's default
      } catch (_) {}
    }
    _searchFocus.unfocus();
    _search.clear();
    _onQuery('');
    setState(() => _listening = true);
    await _speech.listen(
      onResult: _onSpeech,
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  void _onSpeechStatus(String status) {
    if ((status == 'done' || status == 'notListening') && mounted) {
      setState(() => _listening = false);
    }
  }

  void _onSpeech(dynamic r) {
    final String words = (r.recognizedWords as String?) ?? '';
    _search.text = words;
    _search.selection = TextSelection.collapsed(offset: words.length);
    _onQuery(words);
    if (r.finalResult == true && mounted) setState(() => _listening = false);
  }

  // ---------- build ----------

  /// The route line: a white outline under a purple line, so it stays
  /// visible on every map type.
  Set<Polyline> get _polylines {
    final RouteResult? r = _route;
    if (r == null) return const {};
    return {
      Polyline(
        polylineId: const PolylineId('route_outline'),
        points: r.points,
        color: Colors.white,
        width: 10,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
      Polyline(
        polylineId: const PolylineId('route'),
        points: r.points,
        color: PbColors.blue,
        width: 6,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    };
  }

  /// Stations to draw as single pins: not inside a bubble, capped.
  List<StationHit> get _pinHits {
    final List<StationHit> out = [];
    for (final StationHit h in _stations) {
      if (_inCluster.contains(h.station.id)) continue;
      out.add(h);
      if (out.length >= _pinCap) break;
    }
    return out;
  }

  Set<Marker> get _markers {
    final BitmapDescriptor? meIcon = _heading != null ? _beamIcon : _dotIcon;
    final _Picked? pk = _picked;
    final BitmapDescriptor? stIcon = _stationIcon;
    return {
      for (final c in widget.data.chargers)
        if (_valid(c))
          Marker(
            markerId: MarkerId(c.id),
            position: LatLng(c.lat, c.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              c.isApproved
                  ? BitmapDescriptor.hueViolet
                  : BitmapDescriptor.hueOrange,
            ),
            infoWindow: InfoWindow(
              title: c.displayName(widget.data.firstName),
              snippet: c.statusLabel,
              onTap: () => widget.onEdit(c),
            ),
            onTap: () => setState(() {
              _selectedId = c.id;
              _pickedStation = null;
            }),
          ),
      if (stIcon != null)
        for (final StationHit h in _pinHits)
          Marker(
            markerId: MarkerId('st_${h.station.id}'),
            position: LatLng(h.station.lat, h.station.lng),
            icon: stIcon,
            onTap: () => _pickStation(h),
          ),
      for (final _Cluster c in _clusters)
        if (_clusterIcons[c.count] != null)
          Marker(
            markerId: MarkerId(
                'cl_${c.pos.latitude.toStringAsFixed(5)}_${c.pos.longitude.toStringAsFixed(5)}'),
            position: c.pos,
            icon: _clusterIcons[c.count]!,
            anchor: const Offset(0.5, 0.5),
            onTap: () => _map?.animateCamera(CameraUpdate.newLatLngZoom(
              c.pos,
              math.max(_cam.zoom + 2, _clusterBelowZoom + 0.5),
            )),
          ),
      if (pk != null && pk.chargerId == null)
        Marker(
          markerId: const MarkerId('picked'),
          position: pk.pos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      if (_me != null && meIcon != null)
        Marker(
          markerId: const MarkerId('me'),
          position: _me!,
          icon: meIcon,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          rotation: _heading ?? 0,
        ),
    };
  }

  /// A card that floats above the sheet (place, station or route card).
  Widget _cardLayer(BoxConstraints box, Widget child) {
    return ValueListenableBuilder<double>(
      valueListenable: _extent,
      builder: (context, e, _) => Positioned(
        left: 16,
        right: 72,
        bottom: box.maxHeight * e + 12,
        child: IgnorePointer(
          ignoring: e > 0.6,
          child: AnimatedOpacity(
            duration: PbMotion.quick,
            opacity: e > 0.6 ? 0 : 1,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.of(context).padding.top;

    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerMove: (e) {
                if (e.delta.distance > 1.5) _dropFollow();
              },
              child: GoogleMap(
                initialCameraPosition: _cam,
                onMapCreated: (c) {
                  _map = c;
                  _frameIfReady();
                },
                onCameraMove: (pos) {
                  _cam = pos;
                  if ((pos.bearing - _bearing.value).abs() > 0.5) {
                    _bearing.value = pos.bearing;
                  }
                },
                onCameraIdle: _onIdle,
                markers: _markers,
                polylines: _polylines,
                mapType: _mapType,
                trafficEnabled: _traffic,
                padding: EdgeInsets.only(
                  bottom: _padBottom ?? box.maxHeight * 0.40,
                ),
                // We draw our own dot with a heading beam (see _markers).
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                rotateGesturesEnabled: !_northLock,
                tiltGesturesEnabled: false,
                onTap: (_) {
                  _searchFocus.unfocus();
                  if (_selectedId != null ||
                      _picked != null ||
                      _pickedStation != null) {
                    setState(() {
                      _selectedId = null;
                      _picked = null;
                      _pickedStation = null;
                    });
                  }
                },
              ),
            ),
          ),

          // Draggable "Chargers nearby" sheet.
          Positioned.fill(
            child: NotificationListener<DraggableScrollableNotification>(
              onNotification: (n) {
                _extent.value = n.extent;
                // Update the map padding only after the sheet stops moving.
                _padTimer?.cancel();
                _padTimer = Timer(const Duration(milliseconds: 150), () {
                  if (!mounted) return;
                  final double p = box.maxHeight * math.min(n.extent, 0.40);
                  if ((p - (_padBottom ?? 0)).abs() > 1) {
                    setState(() => _padBottom = p);
                  }
                });
                return false;
              },
              child: DraggableScrollableSheet(
                initialChildSize: 0.40,
                minChildSize: 0.16,
                maxChildSize: 0.85,
                snap: true,
                snapSizes: const [0.16, 0.40, 0.85],
                builder: (context, sc) => _sheet(sc),
              ),
            ),
          ),

          // One card above the sheet: the route card wins while a route
          // is loading or shown; otherwise the place or station card.
          if (_routeTo != null)
            _cardLayer(
              box,
              RouteCard(
                title: 'To ${_routeTitle ?? 'destination'}',
                summary: _route == null
                    ? null
                    : '${_route!.durationLabel} · ${_route!.distanceLabel}',
                loading: _routeLoading,
                onStart: () => _openInMaps(_routeTo!),
                onClose: _clearRoute,
              ),
            )
          else if (_picked != null)
            _cardLayer(
              box,
              _PlaceCard(
                picked: _picked!,
                distance: _distanceTo(_picked!.pos),
                onClose: () => setState(() => _picked = null),
                onDirections: () => _startRoute(_picked!.pos, _picked!.title),
              ),
            )
          else if (_pickedStation != null)
              _cardLayer(
                box,
                StationCard(
                  station: _pickedStation!.station,
                  distance: _distanceTo(LatLng(_pickedStation!.station.lat,
                      _pickedStation!.station.lng)) ??
                      _fmtKm(_pickedStation!.km),
                  saved: _saved.containsKey(_pickedStation!.station.id),
                  savedText: _saved[_pickedStation!.station.id]?.chipText ?? '',
                  onClose: () => setState(() => _pickedStation = null),
                  onDirections: () => _startRoute(
                    LatLng(_pickedStation!.station.lat,
                        _pickedStation!.station.lng),
                    _pickedStation!.station.name,
                  ),
                  onSave: () => _saveStation(_pickedStation!.station),
                  onShare: () => _shareStation(_pickedStation!.station),
                  onReport: () => _reportStation(_pickedStation!.station),
                ),
              ),

          // Right-hand control stack: layers, compass, locate.
          // It follows the sheet and hides when the sheet is high.
          ValueListenableBuilder<double>(
            valueListenable: _extent,
            builder: (context, e, _) => Positioned(
              right: 16,
              bottom: box.maxHeight * e + 12,
              child: IgnorePointer(
                ignoring: e > 0.6,
                child: AnimatedOpacity(
                  duration: PbMotion.quick,
                  opacity: e > 0.6 ? 0 : 1,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MapControlButton(
                        icon: LucideIcons.layers,
                        label: 'Map layers',
                        active: _mapType != MapType.normal || _traffic,
                        onTap: _openLayers,
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<double>(
                        valueListenable: _bearing,
                        builder: (context, b, _) => MapControlButton(
                          label: _northLock
                              ? 'Unlock north'
                              : 'Lock map to north',
                          onTap: _toggleNorthLock,
                          child: CompassIcon(bearing: b, locked: _northLock),
                        ),
                      ),
                      const SizedBox(height: 10),
                      MapControlButton(
                        icon: _follow == _Follow.heading
                            ? LucideIcons.navigation
                            : _follow == _Follow.centered
                            ? LucideIcons.locateFixed
                            : LucideIcons.locate,
                        label: 'Use current location',
                        active: _follow != _Follow.free,
                        onTap: _onLocate,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Floating search bar + drop-down.
          Positioned(
            top: top + 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                _searchBar(),
                _dropdown(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    // One slot: mic (also while listening) when the box is empty, else clear.
    final bool showMic = _listening || _search.text.isEmpty;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2614101F),
            blurRadius: 20,
            offset: Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        children: [
          PbLogoMark(size: 40, onTap: () => showAboutSheet(context)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _search,
              focusNode: _searchFocus,
              onChanged: _onQuery,
              textInputAction: TextInputAction.search,
              cursorColor: PbColors.blue,
              style: const TextStyle(
                fontFamily: PbText.family,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: PbColors.indigo,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: _listening ? 'Listening…' : 'Search here',
                hintStyle: const TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: PbColors.muted,
                ),
              ),
            ),
          ),
          if (showMic)
            _BarButton(
              icon: LucideIcons.mic,
              label: _listening ? 'Stop voice search' : 'Voice search',
              filled: _listening,
              onTap: _toggleVoice,
            )
          else
            _BarButton(
              icon: LucideIcons.x,
              label: 'Clear search',
              onTap: () {
                _search.clear();
                _onQuery('');
              },
            ),
          const SizedBox(width: 2),
          PbBadged(
            label: widget.data.bellLabel,
            child: _BarButton(
              icon: LucideIcons.bell,
              label: 'Notifications',
              onTap: widget.onBell,
            ),
          ),
          const SizedBox(width: 4),
          PbBadged(
            label: widget.data.profileIncomplete ? '!' : null,
            child: _ProfileButton(onTap: widget.onProfile),
          ),
        ],
      ),
    );
  }

  Widget _dropdown() {
    if (!(_searchFocus.hasFocus || _listening)) return const SizedBox.shrink();

    final String q = _search.text.trim();
    final List<Widget> rows = [];

    if (q.isEmpty) {
      if (_recents.isEmpty) return const SizedBox.shrink();
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 2),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Recent searches',
                style: TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: PbColors.muted,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                await _history.clear();
                if (mounted) setState(() => _recents = const []);
              },
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Text('Clear', style: PbText.link),
              ),
            ),
          ],
        ),
      ));
      for (final String r in _recents) {
        rows.add(_row(
          icon: LucideIcons.history,
          iconColor: PbColors.muted,
          title: r,
          onTap: () => _useRecent(r),
          trailing: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final List<String> next = await _history.remove(r);
              if (mounted) setState(() => _recents = next);
            },
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(LucideIcons.x, size: 16, color: PbColors.muted),
            ),
          ),
        ));
      }
    } else {
      final List<_Hit> hits = [
        ..._ownHits(q.toLowerCase()),
        for (final PlaceSuggestion p in _matches)
          _Hit(title: p.primary, subtitle: p.secondary, place: p),
      ];
      if (hits.isEmpty) {
        if (q.length < 3 || _searching) return const SizedBox.shrink();
        rows.add(const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No places found. Try another name.',
              style: PbText.bodySmall),
        ));
      } else {
        for (final _Hit h in hits) {
          final bool mine = h.charger != null;
          rows.add(_row(
            icon: mine ? LucideIcons.zap : LucideIcons.mapPin,
            iconColor: mine ? PbColors.yellow : PbColors.blue,
            title: h.title,
            subtitle: h.subtitle,
            onTap: () => _pickHit(h),
          ));
        }
      }
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: PbColors.line, spreadRadius: 1)],
      ),
      child: Column(children: rows),
    );
  }

  Widget _row({
    required IconData icon,
    required Color iconColor,
    required String title,
    String subtitle = '',
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: PbColors.line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: PbText.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: PbColors.indigo,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: PbText.family,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PbColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  // ---------- sheet ----------

  Widget _sheet(ScrollController sc) {
    final HomeData d = widget.data;
    final List<_Near> items = _nearItems();
    final List<Widget> children = [const _Handle(), const SizedBox(height: 14)];

    children.add(SheetModeChips(
      showSaved: _showSaved,
      savedCount: _saved.length,
      onChanged: (v) => setState(() => _showSaved = v),
    ));
    children.add(const SizedBox(height: 14));

    if (_showSaved) {
      children.addAll(_savedRows());
    } else if (_origin == null || (_stationsLoading && items.isEmpty)) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Column(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: PbColors.blue,
              ),
            ),
            SizedBox(height: 12),
            Text('Finding chargers near you…', style: PbText.body),
          ],
        ),
      ));
    } else if (_stationsError && items.isEmpty) {
      children.addAll([
        const SizedBox(height: 16),
        const Text(
          "Couldn't load nearby chargers",
          textAlign: TextAlign.center,
          style: PbText.cardTitle,
        ),
        const SizedBox(height: 6),
        const Text(
          'Check your connection and try again.',
          textAlign: TextAlign.center,
          style: PbText.body,
        ),
        const SizedBox(height: 20),
        PbButton(
          label: 'Try again',
          icon: LucideIcons.refreshCw,
          gradient: true,
          onPressed: () =>
              _loadStations(_origin ?? _fallback, isMe: _originIsMe),
        ),
      ]);
    } else {
      children.add(Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Expanded(
            child: Text(
              'Chargers nearby',
              style: TextStyle(
                fontFamily: PbText.family,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: PbColors.indigo,
              ),
            ),
          ),
          if (_stationsLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: PbColors.blue,
              ),
            )
          else
            Text(
              _stations.length > _listLimit
                  ? 'Nearest $_listLimit in view'
                  : '${items.length} in view',
              style: PbText.bodySmall,
            ),
        ],
      ));
      children.add(Text(
        _originIsMe
            ? 'Nearest first, from your location'
            : 'Nearest first, from the map centre',
        style: PbText.bodySmall,
      ));
      children.add(const SizedBox(height: 14));

      if (items.isEmpty) {
        children.addAll([
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: PbColors.yellow,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.zap, size: 28, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No chargers in this area',
            textAlign: TextAlign.center,
            style: PbText.cardTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Move or zoom the map, or list your own charger.',
            textAlign: TextAlign.center,
            style: PbText.body,
          ),
          const SizedBox(height: 20),
        ]);
      } else {
        for (int i = 0; i < items.length; i++) {
          final _Near it = items[i];
          final Charger? c = it.charger;
          if (c != null) {
            children.add(_RowCard(
              number: i + 1,
              mine: true,
              name: c.displayName(d.firstName),
              subtitle: [
                if (c.locality.isNotEmpty) c.locality,
                _fmtKm(it.km),
              ].join(' · '),
              badge: ChargerStatusBadge(charger: c),
              selected: c.id == _selectedId,
              onTap: () => _focusCharger(c),
              onOpen: () => widget.onEdit(c),
            ));
          } else {
            final StationHit h = it.hit!;
            final Station s = h.station;
            children.add(_RowCard(
              number: i + 1,
              mine: false,
              name: s.name,
              subtitle: [
                _fmtKm(it.km),
                if (s.powerLabel != null) s.powerLabel!,
                if (s.ports > 0)
                  '${s.ports} ${s.ports == 1 ? 'port' : 'ports'}',
              ].join(' · '),
              badge: const _Pill(text: 'Public station'),
              selected: s.id == _selectedId,
              onTap: () => _pickStation(h, move: true),
              onOpen: () => _pickStation(h, move: true),
            ));
          }
          children.add(const SizedBox(height: 12));
        }
      }
      children.add(_AddDashed(onTap: widget.onAdd));
    }

    return Container(
      decoration: const BoxDecoration(
        color: PbColors.white,
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(PbRadii.sheetTop)),
        boxShadow: [
          BoxShadow(
            color: Color(0x2614101F),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: ListView(
        controller: sc,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        children: children,
      ),
    );
  }
}

/// Small rounded label, e.g. "Public station".
class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: PbColors.purpleTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: PbText.family,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: PbColors.blue,
        ),
      ),
    );
  }
}

/// Card shown after picking a search result: name, address, distance and a
/// Directions button.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.picked,
    required this.distance,
    required this.onClose,
    required this.onDirections,
  });

  final _Picked picked;
  final String? distance;
  final VoidCallback onClose;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final String line = [
      if (picked.subtitle.isNotEmpty) picked.subtitle,
      if (distance != null) distance!,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314101F),
            blurRadius: 20,
            offset: Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        picked.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: PbText.family,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: PbColors.indigo,
                        ),
                      ),
                      if (line.isNotEmpty)
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PbText.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(LucideIcons.x, size: 18, color: PbColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PbButton(
              label: 'Directions',
              icon: LucideIcons.navigation,
              gradient: true,
              onPressed: onDirections,
            ),
          ),
        ],
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(
          color: PbColors.line,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// 40px round button used inside the floating search bar.
class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: filled ? PbColors.yellow : PbColors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: filled ? Colors.white : PbColors.indigo,
          ),
        ),
      ),
    );
  }
}

/// One row of the nearby list. [mine] = my charger (orange number),
/// otherwise a public station (purple number).
class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.number,
    required this.mine,
    required this.name,
    required this.subtitle,
    required this.badge,
    required this.selected,
    required this.onTap,
    required this.onOpen,
  });

  final int number;
  final bool mine;
  final String name;
  final String subtitle;
  final Widget badge;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: PbMotion.card,
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        decoration: BoxDecoration(
          color: PbColors.white,
          borderRadius: BorderRadius.circular(PbRadii.row),
          border: Border.all(
            color: selected ? PbColors.blue : PbColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: mine ? PbColors.yellow : PbColors.blue,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: PbText.family,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: PbColors.indigo,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PbText.bodySmall,
                    ),
                  const SizedBox(height: 6),
                  Align(alignment: Alignment.centerLeft, child: badge),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: mine ? 'Open charger' : 'Show station details',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpen,
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(LucideIcons.chevronRight,
                      size: 20, color: PbColors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddDashed extends StatelessWidget {
  const _AddDashed({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add new charger',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          painter: const _DashedRRect(color: PbColors.blue, radius: 20),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.plus, size: 20, color: PbColors.blue),
                SizedBox(width: 8),
                Text(
                  'Add new charger',
                  style: TextStyle(
                    fontFamily: PbText.family,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PbColors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  const _DashedRRect({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(0.75),
        Radius.circular(radius),
      ));
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRect old) =>
      old.color != color || old.radius != radius;
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? photo = FirebaseAuth.instance.currentUser?.photoURL;
    final Widget fallback = _BarButton(
      icon: LucideIcons.user,
      label: 'Profile',
      onTap: onTap,
      filled: true,
    );
    if (photo == null || photo.isEmpty) return fallback;
    return Semantics(
      button: true,
      label: 'Profile',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipOval(
          child: Image.network(
            photo,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          ),
        ),
      ),
    );
  }
}