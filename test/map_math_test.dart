import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:powerbunkhost/features/charge/station_callout.dart';

void main() {
  test('camera target lands the pin where we asked', () {
    const LatLng pin = LatLng(13.0827, 80.2707);
    const Offset centre = Offset(195, 380);
    for (final double bearing in [0.0, 37.0, 270.0]) {
      const Offset at = Offset(195, 420);
      final LatLng t = cameraTargetFor(
        pin,
        at,
        zoom: 15.5,
        bearing: bearing,
        centre: centre,
      );
      final Offset got = mapScreenOf(
        pin,
        CameraPosition(target: t, zoom: 15.5, bearing: bearing),
        centre,
      );
      expect((got - at).distance, lessThan(0.5), reason: 'bearing $bearing');
    }
  });

  test('north is up and east is right at bearing 0', () {
    const CameraPosition cam = CameraPosition(target: LatLng(13, 80), zoom: 14);
    const Offset c = Offset(100, 100);
    expect(mapScreenOf(const LatLng(13.01, 80), cam, c).dy, lessThan(100));
    expect(mapScreenOf(const LatLng(13, 80.01), cam, c).dx, greaterThan(100));
    // 0.01° of longitude at zoom 14 = 256 * 2^14 / 36000 px.
    expect(
      mapScreenOf(const LatLng(13, 80.01), cam, c).dx - 100,
      closeTo(256 * 16384 / 36000, 0.01),
    );
    // Facing east (bearing 90): east is up the screen.
    const CameraPosition east = CameraPosition(
      target: LatLng(13, 80),
      zoom: 14,
      bearing: 90,
    );
    final Offset e = mapScreenOf(const LatLng(13, 80.01), east, c);
    expect(e.dy, lessThan(99));
    expect(e.dx, closeTo(100, 0.01));
  });

  test('callout stays on screen and points at the pin', () {
    final r = calloutPlacement(pinX: 10, width: 300, mapWidth: 390);
    expect(r.left, 16);
    expect(r.pointerX, 22);
    final m = calloutPlacement(pinX: 195, width: 300, mapWidth: 390);
    expect(m.pointerX, 150);
  });
}
