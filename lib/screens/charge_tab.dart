import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';
import 'package:powerbunkhost/features/charge/charge_map_layer.dart';
import 'package:powerbunkhost/features/charge/charge_models.dart';
import 'package:powerbunkhost/features/charge/charge_filters.dart';
import 'package:powerbunkhost/features/charge/charge_search_bar.dart';
import 'package:powerbunkhost/services/support_launcher.dart';
import 'package:powerbunkhost/features/charge/charge_search_dropdown.dart';
import 'package:powerbunkhost/features/charge/charge_sheet.dart';
import 'package:powerbunkhost/features/charge/charge_widgets.dart';
import 'package:powerbunkhost/models/saved_charger.dart';
import 'package:powerbunkhost/models/vehicle.dart';
import 'package:powerbunkhost/services/report_repository.dart';
import 'package:powerbunkhost/services/saved_repository.dart';
import 'package:powerbunkhost/services/vehicle_repository.dart';
import 'package:powerbunkhost/models/charge_request.dart';
import 'package:powerbunkhost/screens/request_screens.dart';
import 'package:powerbunkhost/services/ocm_service.dart';
import 'package:powerbunkhost/services/public_charger_repository.dart';
import 'package:powerbunkhost/services/request_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:powerbunkhost/screens/add_vehicle_screen.dart';
import 'package:powerbunkhost/screens/vehicles_screen.dart';
import 'package:powerbunkhost/widgets/report_sheet.dart';
import 'package:powerbunkhost/widgets/save_tag_sheet.dart';
import 'package:powerbunkhost/widgets/saved_widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:powerbunkhost/services/routes_service.dart';
import 'package:powerbunkhost/services/search_history.dart';
import 'package:powerbunkhost/widgets/compass_icon.dart';
import 'package:powerbunkhost/widgets/map_controls.dart';
import 'package:powerbunkhost/widgets/me_marker.dart';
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
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// Charge tab: full-screen map with the host's chargers and the public
/// stations in the visible area (from StationIndex), a floating search bar
/// (typing, recent searches, voice), map controls (layers, compass / north
/// lock, locate), a draggable "Chargers nearby" sheet sorted nearest to
/// farthest, and in-app driving routes.
///
/// The drawing parts live in lib/features/charge/. This file keeps the logic.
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
  ChargeFilters _filters = const ChargeFilters(); // what the chips set

  /// The chip filters plus the active vehicle's plugs: what the map uses.
  ChargeFilters get _f => _filters.withPlugs(_vehicle?.plugs);
  StreamSubscription<List<Vehicle>>? _vehicleSub;
  List<Vehicle> _vehicles = const [];
  Vehicle? get _vehicle {
    for (final Vehicle v in _vehicles) {
      if (v.active) return v;
    }
    return null;
  }
  final FocusNode _searchFocus = FocusNode();
  final ValueNotifier<double> _extent = ValueNotifier<double>(0.40);
  final ValueNotifier<double> _bearing = ValueNotifier<double>(0);
  late final StationIndex _index;
  late final SavedRepository _savedRepo;
  late final ReportRepository _reportRepo;
  late final OcmService _ocm;
  StreamSubscription<List<Station>>? _pubSub;
  StreamSubscription<List<ChargeRequest>>? _myReqSub;

  /// The driver's request that is still waiting or accepted (one at a time).
  ChargeRequest? _openRequest;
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
  PickedPlace? _picked;

  // Driving route (in-app).
  RouteResult? _route;
  LatLng? _routeTo; // not null = a route is loading or shown
  String? _routeTitle;
  bool _routeLoading = false;
  int _routeSeq = 0;
  LatLng? _routeFrom;

  /// Charging stops on the route, in order (max 3, like Google Maps).
  List<StationHit> _stops = const [];
  static const int _maxStops = 3;
  Object? _alongKey;
  List<NearItem> _alongCache = const [];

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
  List<MapCluster> _clusters = const [];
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

  FollowMode _follow = FollowMode.free;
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
    _ocm = context.read<OcmService>();
    final String? me = FirebaseAuth.instance.currentUser?.uid;
    // Other hosts' live chargers join the map as "Powerbunk" stations.
    _pubSub = context.read<PublicChargerRepository>().watch().listen(
      (list) => _index.setPowerbunk(
          [for (final Station x in list) if (x.hostUid != me) x]),
      onError: (Object e) => debugPrint('[public] $e'),
    );
    _myReqSub = context.read<RequestRepository>().watchMine().listen(
      (list) {
        if (!mounted) return;
        ChargeRequest? open;
        for (final ChargeRequest r in list) {
          if (r.isOpen) {
            open = r;
            break;
          }
        }
        setState(() => _openRequest = open);
      },
      onError: (Object e) => debugPrint('[requests] $e'),
    );
    _savedSub = _savedRepo.watch().listen(
          (list) {
        if (!mounted) return;
        setState(() => _saved = {for (final s in list) s.stationId: s});
      },
      onError: (Object e) => debugPrint('[saved] $e'),
    );
    _vehicleSub = context.read<VehicleRepository>().watch().listen(
      (list) {
        if (!mounted) return;
        setState(() => _vehicles = list);
        _rebuildClusters();
      },
      onError: (Object e) => debugPrint('[vehicles] $e'),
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
    _vehicleSub?.cancel();
    _pubSub?.cancel();
    _myReqSub?.cancel();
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

  /// Vehicle tray: makes [id] the active vehicle (null = any vehicle).
  Future<void> _pickVehicle(String? id) async {
    try {
      await context.read<VehicleRepository>().setActive(id);
    } catch (e) {
      debugPrint('[vehicles] switch failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Couldn't switch vehicle. Check your connection."),
        ));
      }
    }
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

    if (_follow == FollowMode.heading) _followCamera();
    if (mounted && _me != null) setState(() {});
  }

  /// Keeps the camera on my dot (and turned to my heading in heading mode).
  void _followCamera() {
    final GoogleMapController? m = _map;
    final LatLng? me = _me;
    if (m == null || me == null || _follow == FollowMode.free) return;
    double bearing = 0;
    if (!_northLock) {
      bearing = (_follow == FollowMode.heading && _heading != null)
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

  bool _valid(Charger c) => isValidCharger(c);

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
    _fetchArea(b);
  }

  /// Areas outside the stations file (e.g. a search for "Pondicherry"):
  /// ask Open Charge Map live. The index then refreshes the map by itself.
  Future<void> _fetchArea(LatLngBounds b) async {
    if (!_ocm.enabled || _cam.zoom < 9) return;
    final double lat = (b.northeast.latitude + b.southwest.latitude) / 2;
    final double lng = (b.northeast.longitude + b.southwest.longitude) / 2;
    final double radius = Geolocator.distanceBetween(
            lat, lng, b.northeast.latitude, b.northeast.longitude) /
        1000;
    final List<Station>? found = await _ocm.area(lat, lng, radius);
    if (found != null && found.isNotEmpty) _index.addArea(found);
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
      if (_f.active && !_f.matchesStation(h.station)) continue;
      final String key = '${(h.station.lng / lngCell).floor()}_'
          '${(h.station.lat / latCell).floor()}';
      (cells[key] ??= []).add(h);
    }
    final List<MapCluster> out = [];
    final Set<String> ids = {};
    for (final List<StationHit> g in cells.values) {
      if (g.length < 2) continue;
      double lat = 0, lng = 0;
      for (final StationHit h in g) {
        lat += h.station.lat;
        lng += h.station.lng;
        ids.add(h.station.id);
      }
      out.add(MapCluster(LatLng(lat / g.length, lng / g.length), g.length));
    }
    for (final MapCluster c in out) {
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
      if (move) _follow = FollowMode.free;
    });
    if (move) {
      _map?.animateCamera(CameraUpdate.newLatLngZoom(
        LatLng(h.station.lat, h.station.lng),
        math.max(_cam.zoom, 14.5),
      ));
    }
  }

  List<NearItem> _nearItems() {
    final LatLng? o = _origin;
    if (o == null) return const [];
    final LatLngBounds? b = _bounds;
    final List<NearItem> items = [];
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
      if (_f.matchesCharger(c)) items.add(NearItem(km, charger: c));
    }
    for (final StationHit h in _stations.take(_listLimit)) {
      if (!_f.active || _f.matchesStation(h.station)) {
        items.add(NearItem(h.km, hit: h));
      }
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
      case FollowMode.free:
        setState(() => _follow = FollowMode.centered);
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
      case FollowMode.centered:
        if (_northLock) {
          _snack('North lock is on. Tap the compass to unlock.');
          return;
        }
        if (_heading == null) {
          _snack("This phone's compass isn't available.");
          return;
        }
        setState(() => _follow = FollowMode.heading);
        await _map?.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(target: me, zoom: _locateZoom, bearing: _heading!),
        ));
        break;
      case FollowMode.heading:
        setState(() => _follow = FollowMode.centered);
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
      if (_follow == FollowMode.heading) _follow = FollowMode.centered;
    });
    await _map?.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _cam.target, zoom: _cam.zoom),
    ));
  }

  /// I moved the map with my fingers: stop following.
  void _dropFollow() {
    if (_follow != FollowMode.free) setState(() => _follow = FollowMode.free);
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
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
      _follow = FollowMode.free;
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
    return fmtKm(km);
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
    setState(() {
      _route = null;
      _routeFrom = from;
      _routeTo = to;
      _routeTitle = title;
      _stops = const [];
      _follow = FollowMode.free;
    });
    await _drive(fit: true);
  }

  /// (Re)draws the route through the current stops.
  Future<void> _drive({bool fit = false}) async {
    final LatLng? from = _routeFrom, to = _routeTo;
    if (from == null || to == null) return;
    final int mine = ++_routeSeq;
    setState(() => _routeLoading = true);
    try {
      final RouteResult r = await _routes.drive(from, to, via: [
        for (final StationHit h in _stops) LatLng(h.station.lat, h.station.lng),
      ]);
      if (!mounted || mine != _routeSeq) return;
      setState(() {
        _route = r;
        _routeLoading = false;
      });
      if (fit) _fitPoints(r.points);
    } catch (e) {
      debugPrint('[route] failed: $e');
      if (!mounted || mine != _routeSeq) return;
      if (_route != null) {
        // A stop change failed: keep the last route.
        setState(() => _routeLoading = false);
        _snack("Couldn't update the route. Check your connection.");
        return;
      }
      setState(() {
        _routeLoading = false;
        _routeTo = null;
      });
      _snack("Couldn't draw the route here. Opening Google Maps instead.");
      _openInMaps(to);
    }
  }

  /// Adds or removes a charging stop, then redraws the route.
  void _toggleStop(StationHit h) {
    final bool has = _stops.any((x) => x.station.id == h.station.id);
    if (!has && _stops.length >= _maxStops) {
      _snack('Up to $_maxStops stops. Remove one first.');
      return;
    }
    // Keep stops in driving order (the along-route list order).
    final List<String> order = [
      for (final NearItem it in _alongRoute()) it.hit!.station.id,
    ];
    final List<StationHit> next = has
        ? _stops.where((x) => x.station.id != h.station.id).toList()
        : ([..._stops, h]
          ..sort((a, b) => order
              .indexOf(a.station.id)
              .compareTo(order.indexOf(b.station.id))));
    setState(() => _stops = next);
    _drive();
  }

  /// Chargers within 2 km of the route, in driving order. km = how far
  /// along the route they are. Cached until the route, data or filters change.
  List<NearItem> _alongRoute() {
    final RouteResult? r = _route;
    if (r == null || r.points.length < 2) return const [];
    final ChargeFilters f = _f;
    final Object key = Object.hash(
        identityHashCode(r), _index.revision.value, f.type, f.minKw,
        f.maxPrice, f.plugs == null ? null : Object.hashAll(f.plugs!));
    if (key == _alongKey) return _alongCache;

    // Points about every 300 m, each with its distance from the start.
    final List<(LatLng, double)> samples = [];
    double km = 0;
    LatLng prev = r.points.first;
    samples.add((prev, 0));
    for (final LatLng p in r.points.skip(1)) {
      final double d = Geolocator.distanceBetween(
              prev.latitude, prev.longitude, p.latitude, p.longitude) /
          1000;
      km += d;
      if (km - samples.last.$2 >= 0.3) samples.add((p, km));
      prev = p;
    }
    double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
    for (final (LatLng p, double _) in samples) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    const double pad = 0.02; // about 2 km
    final List<NearItem> out = [];
    for (final Station s in _index.all) {
      if (s.lat < minLat - pad || s.lat > maxLat + pad) continue;
      if (s.lng < minLng - pad || s.lng > maxLng + pad) continue;
      if (f.active && !f.matchesStation(s)) continue;
      double best = double.infinity, at = 0;
      final double cosLat = math.cos(s.lat * math.pi / 180);
      for (final (LatLng p, double along) in samples) {
        // Flat-earth distance: fine at 2 km.
        final double dy = (p.latitude - s.lat) * 111.32;
        final double dx = (p.longitude - s.lng) * 111.32 * cosLat;
        final double d = dx * dx + dy * dy;
        if (d < best) {
          best = d;
          at = along;
        }
      }
      if (best <= 4) out.add(NearItem(at, hit: StationHit(s, at)));
    }
    out.sort((a, b) => a.km.compareTo(b.km));
    _alongKey = key;
    _alongCache = out.length > 60 ? out.sublist(0, 60) : out;
    return _alongCache;
  }

  /// "in 18 min" for stop [i]: the legs up to it, added.
  String? _arriveIn(int i) {
    final RouteResult? r = _route;
    if (r == null || r.legSeconds.length <= i || _routeLoading) return null;
    int sum = 0;
    for (int k = 0; k <= i; k++) {
      sum += r.legSeconds[k];
    }
    return 'in ${fmtDuration(sum)}';
  }

  void _clearRoute() {
    _routeSeq++;
    setState(() {
      _route = null;
      _routeTo = null;
      _routeFrom = null;
      _stops = const [];
      _routeLoading = false;
    });
  }

  /// Opens the Google Maps app with turn-by-turn directions.
  Future<void> _openInMaps(LatLng to) async {
    final String via = _routeTo == to && _stops.isNotEmpty
        ? '&waypoints=${Uri.encodeComponent(_stops.map((h) => '${h.station.lat},${h.station.lng}').join('|'))}'
        : '';
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=${to.latitude},${to.longitude}$via&travelmode=driving',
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
  List<SearchHit> _ownHits(String q) {
    if (q.isEmpty) return const [];
    final List<String> words = q.split(RegExp(r'\s+'));
    final List<SearchHit> out = [];
    for (final Charger c in widget.data.chargers) {
      if (!_valid(c)) continue;
      final String name = c.displayName(widget.data.firstName);
      final String hay =
      '$name ${c.addressTitle} ${c.addressSubtitle} ${c.locality}'
          .toLowerCase();
      if (words.every(hay.contains)) {
        out.add(SearchHit(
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
      _follow = FollowMode.free;
      _route = null;
      _routeTo = null;
      _routeLoading = false;
    });
  }

  Future<void> _pickHit(SearchHit h) async {
    final Charger? c = h.charger;
    if (c != null) {
      _remember(h.title);
      _closeSearch();
      setState(() {
        _pickedStation = null;
        _picked = PickedPlace(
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
        _picked = PickedPlace(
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

  /// Stations to draw as single pins: not inside a bubble, capped.
  List<StationHit> get _pinHits {
    final List<StationHit> out = [];
    for (final StationHit h in _stations) {
      if (_inCluster.contains(h.station.id)) continue;
      if (_f.active && !_f.matchesStation(h.station)) continue;
      out.add(h);
      if (out.length >= _pinCap) break;
    }
    return out;
  }

  Set<Marker> get _markers {
    return buildChargeMarkers(
      chargers:
      widget.data.chargers.where(_f.matchesCharger).toList(),
      firstName: widget.data.firstName,
      onChargerTap: (c) => setState(() {
        _selectedId = c.id;
        _pickedStation = null;
      }),
      onChargerInfoTap: widget.onEdit,
      stationIcon: _stationIcon,
      pinHits: _pinHits,
      onStationTap: _pickStation,
      clusters: _clusters,
      clusterIcons: _clusterIcons,
      onClusterTap: (c) => _map?.animateCamera(CameraUpdate.newLatLngZoom(
        c.pos,
        math.max(_cam.zoom + 2, _clusterBelowZoom + 0.5),
      )),
      picked: _picked,
      me: _me,
      meIcon: _heading != null ? _beamIcon : _dotIcon,
      heading: _heading,
    );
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
                polylines: buildRoutePolylines(_route),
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
                stops: [
                  for (int i = 0; i < _stops.length; i++)
                    RouteStopLine(_stops[i].station.name, _arriveIn(i)),
                ],
                onRemoveStop: (i) => _toggleStop(_stops[i]),
                alongCount: _alongRoute().length,
              ),
            )
          else if (_picked != null)
            _cardLayer(
              box,
              ChargePlaceCard(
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
                      fmtKm(_pickedStation!.km),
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
                  onRequest: _pickedStation!.station.isPowerbunk
                      ? () => openRequestCharge(
                          context, _pickedStation!.station)
                      : null,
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
                        icon: _follow == FollowMode.heading
                            ? LucideIcons.navigation
                            : _follow == FollowMode.centered
                            ? LucideIcons.locateFixed
                            : LucideIcons.locate,
                        label: 'Use current location',
                        active: _follow != FollowMode.free,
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
                ChargeSearchBar(
                  controller: _search,
                  focusNode: _searchFocus,
                  data: widget.data,
                  listening: _listening,
                  onChanged: _onQuery,
                  onVoice: _toggleVoice,
                  onClear: () {
                    _search.clear();
                    _onQuery('');
                  },
                  // Hook: later this opens the Support screen.
                  onLogoTap: () => SupportLauncher.open?.call(),
                  onBell: widget.onBell,
                  onProfile: widget.onProfile,
                ),
                if (!_searchFocus.hasFocus) ...[
                  const SizedBox(height: 10),
                  ChargeFilterRow(
                    filters: _filters,
                    vehicles: _vehicles,
                    onPickVehicle: _pickVehicle,
                    onAddVehicle: () => openAddVehicle(context),
                    onManageVehicles: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const VehiclesScreen()),
                    ),
                    onChanged: (f) {
                      setState(() => _filters = f);
                      _rebuildClusters();
                    },
                  ),
                  if (_openRequest != null) ...[
                    const SizedBox(height: 8),
                    ChargeRequestBanner(
                      request: _openRequest!,
                      onTap: () => openRequestStatus(context, _openRequest!.id),
                    ),
                  ],
                ],
                _dropdown(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Works out what the drop-down should list, then lets the widget draw it.
  Widget _dropdown() {
    final String q = _search.text.trim();
    final List<SearchHit> hits = q.isEmpty
        ? const []
        : [
      ..._ownHits(q.toLowerCase()),
      for (final PlaceSuggestion p in _matches)
        SearchHit(title: p.primary, subtitle: p.secondary, place: p),
    ];
    return ChargeSearchDropdown(
      active: _searchFocus.hasFocus || _listening,
      query: q,
      recents: _recents,
      hits: hits,
      searching: _searching,
      onClearRecents: () async {
        await _history.clear();
        if (mounted) setState(() => _recents = const []);
      },
      onRemoveRecent: (r) async {
        final List<String> next = await _history.remove(r);
        if (mounted) setState(() => _recents = next);
      },
      onUseRecent: _useRecent,
      onPickHit: _pickHit,
      saved: _saved.values.toList()
        ..sort((a, b) => (b.savedAt ?? DateTime.now())
            .compareTo(a.savedAt ?? DateTime.now())),
      onPickSaved: (s) {
        _closeSearch();
        _openSaved(s);
      },
    );
  }

  // ---------- sheet ----------

  Widget _sheet(ScrollController sc) {
    return ChargeSheet(
      scrollController: sc,
      data: widget.data,
      items: _route != null ? _alongRoute() : _nearItems(),
      showSaved: _showSaved,
      savedCount: _saved.length,
      savedRows: _showSaved ? _savedRows() : const [],
      hasOrigin: _origin != null,
      stationsLoading: _stationsLoading,
      stationsError: _stationsError,
      stationCount: _stations.length,
      listLimit: _listLimit,
      originIsMe: _originIsMe,
      selectedId: _selectedId,
      onModeChanged: (v) => setState(() => _showSaved = v),
      onRetry: () => _loadStations(_origin ?? _fallback, isMe: _originIsMe),
      onFocusCharger: _focusCharger,
      onOpenCharger: widget.onEdit,
      onPickStation: _route != null
          ? (h) => _map?.animateCamera(CameraUpdate.newLatLngZoom(
              LatLng(h.station.lat, h.station.lng), math.max(_cam.zoom, 14)))
          : (h) => _pickStation(h, move: true),
      onAdd: widget.onAdd,
      filtered: _f.active,
      stopIds: {for (final StationHit h in _stops) h.station.id},
      onToggleStop: _route != null ? _toggleStop : null,
    );
  }
}