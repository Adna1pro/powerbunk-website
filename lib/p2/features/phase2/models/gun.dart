
const maxGuns = 4;
const _ids = ['A', 'B', 'C', 'D'];

class Gun {
  final String id; // A to D, unique within one charger
  final String connector; // type2, ccs2, socket, ...
  final bool inService; // set by the host, not live status

  const Gun({required this.id, required this.connector, this.inService = true});

  Gun copyWith({String? connector, bool? inService}) => Gun(
    id: id,
    connector: connector ?? this.connector,
    inService: inService ?? this.inService,
  );

  Map<String, dynamic> toJson() =>
      {'id': id, 'connector': connector, 'inService': inService};

  factory Gun.fromJson(Map<String, dynamic> j) => Gun(
    id: j['id'] as String,
    connector: j['connector'] as String,
    inService: j['inService'] as bool? ?? true,
  );
}

/// First free letter, or null when the charger already has 4 guns.
String? nextGunId(List<Gun> guns) {
  for (final id in _ids) {
    if (!guns.any((g) => g.id == id)) return id;
  }
  return null;
}

/// Starting list for a charger saved before guns existed.
List<Gun> gunsFromConnectors(Iterable<String> connectors) {
  final known = connectors.where((c) => c != 'idk').take(maxGuns).toList();
  return [
    for (var i = 0; i < known.length; i++)
      Gun(id: _ids[i], connector: known[i]),
  ];
}