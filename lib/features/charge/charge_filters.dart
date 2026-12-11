// lib/features/charge/charge_filters.dart
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/models/vehicle.dart';

/// Edit these lists to change the options in the trays.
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
    if (maxPrice != null) {
      // Only Powerbunk chargers have a price; public stations list none.
      final int? p = s.price;
      if (p == null || p > maxPrice!) return false;
    }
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
    !s.isPowerbunk &&
    (s.kwMax == null || s.kwMax! <= 0 || s.connectors.isEmpty);

enum _Tray { vehicle, power, price }

/// The chips under the search bar. One tap for the common filter (Fast);
/// the others open a small tray right under the chips, so the thumb never
/// travels to the bottom of the screen and back.
class ChargeFilterRow extends StatefulWidget {
  const ChargeFilterRow({
    super.key,
    required this.filters,
    required this.onChanged,
    this.vehicles = const [],
    this.onPickVehicle,
    this.onAddVehicle,
    this.onManageVehicles,
  });

  final ChargeFilters filters;
  final ValueChanged<ChargeFilters> onChanged;

  /// The driver's vehicles; the active one filters plugs.
  final List<Vehicle> vehicles;

  /// A vehicle id, or null for "Any vehicle".
  final ValueChanged<String?>? onPickVehicle;

  /// Shows the vehicle chip when set.
  final VoidCallback? onAddVehicle;
  final VoidCallback? onManageVehicles;

  @override
  State<ChargeFilterRow> createState() => _ChargeFilterRowState();
}

class _ChargeFilterRowState extends State<ChargeFilterRow> {
  _Tray? _open;

  ChargeFilters get _f => widget.filters;

  Vehicle? get _active {
    for (final Vehicle v in widget.vehicles) {
      if (v.active) return v;
    }
    return null;
  }

  void _toggle(_Tray t) => setState(() => _open = _open == t ? null : t);

  void _close() {
    if (_open != null) setState(() => _open = null);
  }

  /// Applies a choice and closes the tray.
  void _apply(ChargeFilters f) {
    setState(() => _open = null);
    widget.onChanged(f);
  }

  void _vehicleChip() {
    if (widget.vehicles.isEmpty) {
      _close();
      widget.onAddVehicle?.call();
    } else {
      _toggle(_Tray.vehicle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Vehicle? v = _active;
    final bool fast = _f.type == 'DC';
    return TapRegion(
      onTapOutside: (_) => _close(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              children: [
                if (widget.onAddVehicle != null) ...[
                  _Capsule(
                    label:
                        v?.shortName ??
                        (widget.vehicles.isEmpty ? 'My EV' : 'Any EV'),
                    icon: widget.vehicles.isEmpty
                        ? LucideIcons.plus
                        : LucideIcons.car,
                    on: v != null,
                    arrow: widget.vehicles.isNotEmpty,
                    open: _open == _Tray.vehicle,
                    onTap: _vehicleChip,
                  ),
                  const SizedBox(width: 8),
                ],
                _Capsule(
                  label: 'Fast',
                  icon: LucideIcons.zap,
                  on: fast,
                  onTap: () => _apply(_f.withType(fast ? null : 'DC')),
                ),
                const SizedBox(width: 8),
                _Capsule(
                  label: _f.minKw != null ? '${_f.minKw!.round()}+ kW' : 'kW',
                  on: _f.minKw != null,
                  arrow: true,
                  open: _open == _Tray.power,
                  onTap: () => _toggle(_Tray.power),
                ),
                const SizedBox(width: 8),
                _Capsule(
                  label: _f.maxPrice != null
                      ? 'Up to ₹${_f.maxPrice}'
                      : 'Price',
                  on: _f.maxPrice != null,
                  arrow: true,
                  open: _open == _Tray.price,
                  onTap: () => _toggle(_Tray.price),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: PbMotion.quick,
            curve: PbMotion.curve,
            alignment: Alignment.topCenter,
            child: _open == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _TrayCard(child: _tray(_open!, v)),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tray(_Tray t, Vehicle? active) {
    switch (t) {
      case _Tray.vehicle:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Vehicle x in widget.vehicles)
                  _Option(
                    label: x.shortName,
                    on: x.active,
                    onTap: () {
                      _close();
                      widget.onPickVehicle?.call(x.id);
                    },
                  ),
                _Option(
                  label: 'Any vehicle',
                  on: active == null,
                  onTap: () {
                    _close();
                    widget.onPickVehicle?.call(null);
                  },
                ),
                _Option(
                  label: 'Add',
                  icon: LucideIcons.plus,
                  on: false,
                  onTap: () {
                    _close();
                    widget.onAddVehicle?.call();
                  },
                ),
              ],
            ),
            _TrayFoot(
              text: active == null
                  ? 'Showing every plug.'
                  : 'Showing plugs that fit: ${active.plugsLabel}.',
              action: 'Manage',
              onAction: () {
                _close();
                widget.onManageVehicles?.call();
              },
            ),
          ],
        );
      case _Tray.power:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Option(
              label: 'Any',
              on: _f.minKw == null,
              onTap: () => _apply(_f.withKw(null)),
            ),
            for (final double k in kKwOptions)
              _Option(
                label: '${k.round()}+ kW',
                on: _f.minKw == k,
                onTap: () => _apply(_f.withKw(k)),
              ),
          ],
        );
      case _Tray.price:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Option(
                  label: 'Any',
                  on: _f.maxPrice == null,
                  onTap: () => _apply(_f.withPrice(null)),
                ),
                for (final int p in kPriceOptions)
                  _Option(
                    label: '₹$p',
                    on: _f.maxPrice == p,
                    onTap: () => _apply(_f.withPrice(p)),
                  ),
              ],
            ),
            const _TrayFoot(
              text:
                  'Max price per kWh. Public stations don\'t list prices, so only '
                  'Powerbunk chargers show.',
            ),
          ],
        );
    }
  }
}

class _TrayCard extends StatelessWidget {
  const _TrayCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x290A0A0A),
            blurRadius: 18,
            offset: Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TrayFoot extends StatelessWidget {
  const _TrayFoot({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 0, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: PbText.bodySmall.copyWith(fontSize: 13)),
          ),
          if (action != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                child: Text(
                  action!,
                  style: PbText.chip.copyWith(
                    fontSize: 13.5,
                    color: PbColors.ink,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A choice inside a tray.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: PbMotion.quick,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: on ? PbColors.ink : PbColors.backdrop,
            borderRadius: BorderRadius.circular(PbRadii.chip),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: on ? PbColors.white : PbColors.ink),
                const SizedBox(width: 6),
              ] else if (on) ...[
                const Icon(LucideIcons.check, size: 16, color: PbColors.white),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: on ? PbColors.white : PbColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chip in the row. [arrow] = opens a tray; it turns while [open].
class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
    this.arrow = false,
    this.open = false,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;
  final bool arrow;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final Color fg = on ? PbColors.white : PbColors.ink;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: PbMotion.quick,
          alignment: Alignment.center,
          padding: EdgeInsets.fromLTRB(
            icon != null ? 12 : 16,
            0,
            arrow ? 10 : 16,
            0,
          ),
          decoration: BoxDecoration(
            color: on ? PbColors.ink : PbColors.white,
            borderRadius: BorderRadius.circular(PbRadii.chip),
            border: Border.all(
              color: on || open ? PbColors.ink : PbColors.line,
              width: open && !on ? 1.5 : 1,
            ),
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
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              // Long vehicle names get cut, so all four chips fit a phone.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PbText.family,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              if (arrow) ...[
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: PbMotion.quick,
                  child: Icon(LucideIcons.chevronDown, size: 15, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
