// lib/features/charge/charge_filters.dart
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/models/station.dart';

/// Edit these lists to change the options in the sheets.
const List<double> kKwOptions = [7, 22, 50];
const List<int> kPriceOptions = [10, 15, 20]; // rupees per kWh

class ChargeFilters {
  const ChargeFilters({this.type, this.minKw, this.maxPrice, this.plugs});

  final String? type; // 'AC' or 'DC'
  final double? minKw;
  final int? maxPrice;

  /// Plugs of the active vehicle (models/vehicle.dart); null = any plug.
  final List<String>? plugs;

  bool get active =>
      type != null || minKw != null || maxPrice != null || plugs != null;

  ChargeFilters withType(String? v) =>
      ChargeFilters(type: v, minKw: minKw, maxPrice: maxPrice, plugs: plugs);
  ChargeFilters withKw(double? v) =>
      ChargeFilters(type: type, minKw: v, maxPrice: maxPrice, plugs: plugs);
  ChargeFilters withPrice(int? v) =>
      ChargeFilters(type: type, minKw: minKw, maxPrice: v, plugs: plugs);
  ChargeFilters withPlugs(List<String>? v) =>
      ChargeFilters(type: type, minKw: minKw, maxPrice: maxPrice, plugs: v);

  /// Unknown specs never match while a filter is on.
  bool matchesStation(Station s) {
    if (plugs != null && !s.connectors.any(plugs!.contains)) return false;
    if (type != null) {
      final bool ok = type == 'DC' ? s.hasDc : s.hasAc;
      if (!ok) return false;
    }
    if (minKw != null) {
      final double? k = s.kwMax;
      if (k == null || k <= 0 || k < minKw!) return false;
    }
    if (maxPrice != null) return false; // public stations list no price
    return true;
  }

  bool matchesCharger(Charger c) {
    if (plugs != null) {
      final String? plug = switch (c.kind) {
        ChargerKind.homeSocket || ChargerKind.portable => '3-pin',
        ChargerKind.acCharger => 'Type 2',
        ChargerKind.dcFast => 'CCS2',
        ChargerKind.evCharger => null,
      };
      if (plug == null || !plugs!.contains(plug)) return false;
    }
    if (type != null) {
      final String? t = switch (c.kind) {
        ChargerKind.dcFast => 'DC',
        ChargerKind.evCharger => null,
        _ => 'AC',
      };
      if (t != type) return false;
    }
    if (minKw != null) return false; // no power value stored yet
    if (maxPrice != null) {
      final int? p = c.price;
      if (p == null || p > maxPrice!) return false;
    }
    return true;
  }
}

/// Shown as an "Unverified" label when NO filter is on.
bool isUnverifiedStation(Station s) =>
    s.kwMax == null || s.kwMax! <= 0 || s.connectors.isEmpty;

/// The row of capsules under the search bar.
class ChargeFilterRow extends StatelessWidget {
  const ChargeFilterRow({
    super.key,
    required this.filters,
    required this.onChanged,
    this.vehicle,
    this.onVehicle,
  });

  final ChargeFilters filters;
  final ValueChanged<ChargeFilters> onChanged;

  /// Active vehicle's short name ("Nexon EV"); null = no vehicle filter.
  final String? vehicle;

  /// Opens "Find chargers for" (or "Add a vehicle" when there is none).
  final VoidCallback? onVehicle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        children: [
          if (onVehicle != null) ...[
            _Capsule(
              label: vehicle ?? 'My EV',
              icon: LucideIcons.car,
              trailing: true,
              on: vehicle != null,
              onTap: onVehicle!,
            ),
            const SizedBox(width: 8),
          ],
          _Capsule(
            label: filters.type ?? 'Type',
            on: filters.type != null,
            onTap: () => _pick<String>(
              context,
              'Charger type',
              const [('Any', null), ('AC', 'AC'), ('DC', 'DC')],
                  (v) => onChanged(filters.withType(v)),
            ),
          ),
          const SizedBox(width: 8),
          _Capsule(
            label: filters.minKw != null ? '${filters.minKw!.round()}+ kW' : 'kW',
            on: filters.minKw != null,
            onTap: () => _pick<double>(
              context,
              'Minimum power',
              [
                const ('Any', null),
                for (final double k in kKwOptions) ('${k.round()} kW or more', k),
              ],
                  (v) => onChanged(filters.withKw(v)),
            ),
          ),
          const SizedBox(width: 8),
          _Capsule(
            label: filters.maxPrice != null ? 'Up to ₹${filters.maxPrice}' : 'Price',
            on: filters.maxPrice != null,
            onTap: () => _pick<int>(
              context,
              'Price per kWh',
              [
                const ('Any', null),
                for (final int p in kPriceOptions) ('Up to ₹$p', p),
              ],
                  (v) => onChanged(filters.withPrice(v)),
            ),
          ),
          if (filters.active) ...[
            const SizedBox(width: 8),
            _Capsule(
              label: 'Clear',
              on: false,
              onTap: () => onChanged(const ChargeFilters()),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pick<T>(BuildContext context, String title,
      List<(String, T?)> options, ValueChanged<T?> onPick) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: PbColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(PbRadii.sheetTop)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: PbText.cardTitle),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (String label, T? value) in options)
                    _Capsule(
                      label: label,
                      on: false,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        onPick(value);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
    this.trailing = false,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;
  final bool trailing; // a small down arrow: this opens a picker

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: on ? PbColors.ink : PbColors.white,
          borderRadius: BorderRadius.circular(PbRadii.chip),
          border: Border.all(color: on ? PbColors.ink : PbColors.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0A0A0A),
              blurRadius: 10,
              offset: Offset(0, 3),
              spreadRadius: -3,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: on ? PbColors.white : PbColors.ink),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: PbText.family,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: on ? PbColors.white : PbColors.ink,
              ),
            ),
            if (trailing) ...[
              const SizedBox(width: 4),
              Icon(LucideIcons.chevronDown,
                  size: 14, color: on ? PbColors.white : PbColors.ink),
            ],
          ],
        ),
      ),
    );
  }
}
