// lib/core/config/charger_config.dart
import '../../features/phase2/models/models.dart';

class ChargerSpec {
  final ChargerCat cat;
  final String label, power;
  final int min, max, def;
  const ChargerSpec(this.cat, this.label, this.power, this.min, this.max, this.def);
}

class ChargerConfig {
  static const specs = <ChargerCat, ChargerSpec>{
    ChargerCat.socket6a: ChargerSpec(ChargerCat.socket6a, '6A Socket', 'Up to 1.3 kW', 8, 12, 10),
    ChargerCat.socket16a: ChargerSpec(ChargerCat.socket16a, '16A Socket', 'Up to 3.3 kW', 8, 14, 10),
    ChargerCat.portableAc: ChargerSpec(ChargerCat.portableAc, 'Portable EV Charger', '2.2–3.6 kW', 10, 15, 12),
    ChargerCat.acWallbox: ChargerSpec(ChargerCat.acWallbox, 'AC Wallbox', '3.7–7.4 kW', 10, 16, 13),
    ChargerCat.acFast: ChargerSpec(ChargerCat.acFast, 'AC Fast Charger', '11–22 kW', 12, 18, 15),
    ChargerCat.dcStandard: ChargerSpec(ChargerCat.dcStandard, 'DC Charger', '15–30 kW', 14, 20, 17),
    ChargerCat.dcFast: ChargerSpec(ChargerCat.dcFast, 'DC Fast Charger', '30–60 kW', 16, 24, 20),
    ChargerCat.dcSuper: ChargerSpec(ChargerCat.dcSuper, 'DC Super-fast Charger', '60–120 kW', 18, 26, 22),
    ChargerCat.dcUltra: ChargerSpec(ChargerCat.dcUltra, 'DC Ultra-fast Charger', '120–350+ kW', 20, 30, 25),
  };

  static ChargerSpec of(ChargerCat c) => specs[c]!;

  static ChargerCat? autoCat(Phase1Charger p) => switch (p) {
        Phase1Charger.portable => ChargerCat.portableAc,
        Phase1Charger.wallbox => ChargerCat.acWallbox,
        Phase1Charger.acfast => ChargerCat.acFast,
        _ => null, // socket, dc, unknown
      };

  static bool isDc(ChargerCat? c) =>
      c == ChargerCat.dcStandard ||
      c == ChargerCat.dcFast ||
      c == ChargerCat.dcSuper ||
      c == ChargerCat.dcUltra;
}
