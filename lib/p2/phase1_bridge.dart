import '../models/charger.dart' as p1;
import 'features/phase2/models/models.dart' as p2;

/// Turns a saved Phase 1 charger into Phase 2's starting answers.
p2.Phase1Data phase1DataFor(p1.Charger c, String phone) => p2.Phase1Data(
  hostType: c.property == 'commercial'
      ? p2.HostType.commercial
      : p2.HostType.individual,
  phone: phone,
  address: '${c.addressTitle}, ${c.addressSubtitle}',
  lat: c.lat,
  lng: c.lng,
  chargers: [
    switch (c.kind) {
      p1.ChargerKind.homeSocket => p2.Phase1Charger.socket,
      p1.ChargerKind.acCharger => p2.Phase1Charger.wallbox,
      p1.ChargerKind.portable => p2.Phase1Charger.portable,
      p1.ChargerKind.dcFast => p2.Phase1Charger.dc,
      p1.ChargerKind.evCharger => p2.Phase1Charger.unknown,
    }
  ],
  knownConnectors: const [[]],
);