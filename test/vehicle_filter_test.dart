import 'package:flutter_test/flutter_test.dart';
import 'package:powerbunkhost/features/charge/charge_filters.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/models/vehicle.dart';

Station _st(List<String> plugs) => Station(
  id: 'ocm_1',
  name: 'Test',
  address: '',
  lat: 13,
  lng: 80,
  connectors: plugs,
  ports: 1,
  kwPerPort: const [],
  kwMax: 30,
  operator: null,
  source: 'ocm',
  otherNames: const [],
);

void main() {
  test('active vehicle shows only stations with a plug that fits', () {
    final EvModel nexon = searchCatalog('nexon').single;
    final ChargeFilters f = const ChargeFilters().withPlugs(nexon.plugs);
    expect(f.active, isTrue);
    expect(f.matchesStation(_st(['CCS2'])), isTrue);
    expect(f.matchesStation(_st(['Type 2'])), isTrue);
    expect(f.matchesStation(_st(['3-pin'])), isFalse);
    expect(f.matchesStation(_st(const [])), isFalse);
  });

  test('Any vehicle (null plugs) filters nothing', () {
    const ChargeFilters f = ChargeFilters();
    expect(f.withPlugs(null).active, isFalse);
    expect(f.withPlugs(null).matchesStation(_st(['3-pin'])), isTrue);
  });

  test('catalog: brands per type and search', () {
    expect(brandsOf(VehicleType.car), contains('Tata'));
    expect(modelsOf(VehicleType.twoWheeler, 'Ather'), isNotEmpty);
    expect(searchCatalog('ather 450').length, 2);
    expect(searchCatalog('  '), isEmpty);
  });
}
