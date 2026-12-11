import 'package:cloud_firestore/cloud_firestore.dart';

/// Plug names, spelled exactly like Station.connectors so they can be
/// matched against the charger data.
const String kCcs2 = 'CCS2';
const String kType2 = 'Type 2';
const String kGbt = 'GB/T';
const String kChademo = 'CHAdeMO';
const String kThreePin = '3-pin';
const String kLeccs = 'LECCS';

/// Every plug a driver can pick by hand ("Change" on the add screen).
const List<String> kAllPlugs = [
  kCcs2,
  kType2,
  kGbt,
  kChademo,
  kThreePin,
  kLeccs,
];

/// DC plugs; the rest are AC.
const Set<String> kDcPlugs = {kCcs2, kGbt, kChademo, kLeccs};

String plugLabel(String p) => '$p · ${kDcPlugs.contains(p) ? 'DC' : 'AC'}';

enum VehicleType { car, twoWheeler, threeWheeler }

extension VehicleTypeX on VehicleType {
  String get label => switch (this) {
    VehicleType.car => 'Car',
    VehicleType.twoWheeler => '2-wheeler',
    VehicleType.threeWheeler => '3-wheeler',
  };

  static VehicleType parse(Object? v) => VehicleType.values.firstWhere(
    (t) => t.name == v,
    orElse: () => VehicleType.car,
  );
}

/// One EV the driver owns. Lives at users/{uid}/vehicles/{id}.
/// The one with active == true filters the map.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.type,
    required this.brand,
    required this.model,
    required this.plugs,
    this.active = false,
    this.addedAt,
  });

  final String id;
  final VehicleType type;
  final String brand;
  final String model;
  final List<String> plugs;
  final bool active;
  final DateTime? addedAt;

  String get name => '$brand $model'.trim();

  /// Short name for the map chip: "Nexon EV".
  String get shortName => model.isNotEmpty ? model : brand;

  String get plugsLabel => plugs.join(', ');

  static Vehicle? tryFromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final Map<String, dynamic>? m = d.data();
    if (m == null) return null;
    final List<String> plugs = [
      for (final Object? p in (m['plugs'] as List?) ?? const [])
        if (p is String && p.isNotEmpty) p,
    ];
    final String brand = (m['brand'] as String?)?.trim() ?? '';
    final String model = (m['model'] as String?)?.trim() ?? '';
    if (brand.isEmpty && model.isEmpty) return null;
    return Vehicle(
      id: d.id,
      type: VehicleTypeX.parse(m['type']),
      brand: brand,
      model: model,
      plugs: plugs,
      active: m['active'] == true,
      addedAt: (m['addedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// One model in the catalog.
class EvModel {
  const EvModel(this.type, this.brand, this.model, this.plugs);

  final VehicleType type;
  final String brand;
  final String model;
  final List<String> plugs;

  String get name => '$brand $model';
}

const List<String> _car = [kCcs2, kType2];
const List<String> _acCar = [kType2];
const List<String> _bike = [kThreePin];
const List<String> _ather = [kLeccs, kThreePin];

/// EVs sold in India. Add a line here to add a model; brands and the
/// type → brand → model lists are worked out from it.
const List<EvModel> kEvCatalog = [
  // Cars
  EvModel(VehicleType.car, 'Tata', 'Nexon EV', _car),
  EvModel(VehicleType.car, 'Tata', 'Punch EV', _car),
  EvModel(VehicleType.car, 'Tata', 'Tiago EV', _car),
  EvModel(VehicleType.car, 'Tata', 'Tigor EV', _car),
  EvModel(VehicleType.car, 'Tata', 'Curvv EV', _car),
  EvModel(VehicleType.car, 'Tata', 'Harrier EV', _car),
  EvModel(VehicleType.car, 'MG', 'Windsor EV', _car),
  EvModel(VehicleType.car, 'MG', 'ZS EV', _car),
  EvModel(VehicleType.car, 'MG', 'Comet EV', _acCar),
  EvModel(VehicleType.car, 'Mahindra', 'XUV400', _car),
  EvModel(VehicleType.car, 'Mahindra', 'BE 6', _car),
  EvModel(VehicleType.car, 'Mahindra', 'XEV 9e', _car),
  EvModel(VehicleType.car, 'Hyundai', 'Creta Electric', _car),
  EvModel(VehicleType.car, 'Hyundai', 'Ioniq 5', _car),
  EvModel(VehicleType.car, 'Hyundai', 'Kona Electric', _car),
  EvModel(VehicleType.car, 'Maruti Suzuki', 'e Vitara', _car),
  EvModel(VehicleType.car, 'BYD', 'Atto 3', _car),
  EvModel(VehicleType.car, 'BYD', 'Seal', _car),
  EvModel(VehicleType.car, 'BYD', 'eMAX 7', _car),
  EvModel(VehicleType.car, 'Kia', 'EV6', _car),
  EvModel(VehicleType.car, 'Kia', 'EV9', _car),
  EvModel(VehicleType.car, 'Citroen', 'eC3', _car),
  EvModel(VehicleType.car, 'Tesla', 'Model Y', _car),
  EvModel(VehicleType.car, 'BMW', 'iX1', _car),
  EvModel(VehicleType.car, 'BMW', 'i4', _car),
  EvModel(VehicleType.car, 'BMW', 'iX', _car),
  EvModel(VehicleType.car, 'Mercedes-Benz', 'EQA', _car),
  EvModel(VehicleType.car, 'Mercedes-Benz', 'EQB', _car),
  EvModel(VehicleType.car, 'Mercedes-Benz', 'EQS', _car),
  EvModel(VehicleType.car, 'Volvo', 'EX40', _car),
  EvModel(VehicleType.car, 'Volvo', 'EC40', _car),
  // 2-wheelers
  EvModel(VehicleType.twoWheeler, 'Ather', '450X', _ather),
  EvModel(VehicleType.twoWheeler, 'Ather', '450 Apex', _ather),
  EvModel(VehicleType.twoWheeler, 'Ather', 'Rizta', _ather),
  EvModel(VehicleType.twoWheeler, 'Ola', 'S1 Pro', _bike),
  EvModel(VehicleType.twoWheeler, 'Ola', 'S1 Air', _bike),
  EvModel(VehicleType.twoWheeler, 'Ola', 'S1 X', _bike),
  EvModel(VehicleType.twoWheeler, 'TVS', 'iQube', _bike),
  EvModel(VehicleType.twoWheeler, 'Bajaj', 'Chetak', _bike),
  EvModel(VehicleType.twoWheeler, 'Hero', 'Vida V1', _bike),
  EvModel(VehicleType.twoWheeler, 'Honda', 'Activa e', _bike),
  EvModel(VehicleType.twoWheeler, 'Revolt', 'RV400', _bike),
  EvModel(VehicleType.twoWheeler, 'Ultraviolette', 'F77', [kCcs2, kThreePin]),
  // 3-wheelers
  EvModel(VehicleType.threeWheeler, 'Mahindra', 'Treo', _bike),
  EvModel(VehicleType.threeWheeler, 'Piaggio', 'Ape E-City', _bike),
  EvModel(VehicleType.threeWheeler, 'Bajaj', 'RE E-TEC', _bike),
  EvModel(VehicleType.threeWheeler, 'Euler', 'HiLoad EV', [kCcs2, kType2]),
];

List<String> brandsOf(VehicleType t) {
  final List<String> out = [];
  for (final EvModel m in kEvCatalog) {
    if (m.type == t && !out.contains(m.brand)) out.add(m.brand);
  }
  return out;
}

List<EvModel> modelsOf(VehicleType t, String brand) => [
  for (final EvModel m in kEvCatalog)
    if (m.type == t && m.brand == brand) m,
];

/// "nexon" or "ather 450" -> matching models, best first.
List<EvModel> searchCatalog(String q) {
  final List<String> words = q
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return const [];
  return [
    for (final EvModel m in kEvCatalog)
      if (words.every(m.name.toLowerCase().contains)) m,
  ];
}
