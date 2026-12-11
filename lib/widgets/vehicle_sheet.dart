import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/vehicle.dart';
import 'package:powerbunkhost/screens/add_vehicle_screen.dart';
import 'package:powerbunkhost/screens/vehicles_screen.dart';
import 'package:powerbunkhost/services/vehicle_repository.dart';
import 'package:provider/provider.dart';

/// The vehicle chip on the map. No vehicles yet: straight to "Add a
/// vehicle". Otherwise: "Find chargers for" with every vehicle + Any vehicle.
Future<void> openVehicleSwitch(
  BuildContext context,
  List<Vehicle> vehicles,
) async {
  if (vehicles.isEmpty) {
    await openAddVehicle(context);
    return;
  }
  final VehicleRepository repo = context.read<VehicleRepository>();
  final _Pick? pick = await showModalBottomSheet<_Pick>(
    context: context,
    backgroundColor: PbColors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(PbRadii.sheetTop),
      ),
    ),
    builder: (ctx) => _SwitchSheet(vehicles: vehicles),
  );
  if (pick == null || !context.mounted) return;
  switch (pick.action) {
    case _Action.select:
      try {
        await repo.setActive(pick.id);
      } catch (e) {
        debugPrint('[vehicles] switch failed: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Couldn't switch. Check your connection."),
            ),
          );
        }
      }
    case _Action.add:
      await openAddVehicle(context);
    case _Action.manage:
      await Navigator.of(
        context,
      ).push<void>(MaterialPageRoute(builder: (_) => const VehiclesScreen()));
  }
}

enum _Action { select, add, manage }

class _Pick {
  const _Pick(this.action, [this.id]);

  final _Action action;
  final String? id; // null with select = Any vehicle
}

class _SwitchSheet extends StatelessWidget {
  const _SwitchSheet({required this.vehicles});

  final List<Vehicle> vehicles;

  @override
  Widget build(BuildContext context) {
    final bool anyOn = !vehicles.any((v) => v.active);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: PbColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Find chargers for', style: PbText.cardTitle),
            const SizedBox(height: 2),
            const Text(
              'Only plugs that fit this vehicle are shown.',
              style: PbText.bodySmall,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final Vehicle v in vehicles)
                    _Row(
                      icon: v.type == VehicleType.twoWheeler
                          ? LucideIcons.scooter
                          : LucideIcons.car,
                      title: v.name,
                      subtitle: '${v.type.label} · ${v.plugsLabel}',
                      on: v.active,
                      onTap: () => Navigator.of(
                        context,
                      ).pop(_Pick(_Action.select, v.id)),
                    ),
                  _Row(
                    icon: LucideIcons.plug,
                    title: 'Any vehicle',
                    subtitle: 'Show every charger',
                    on: anyOn,
                    onTap: () =>
                        Navigator.of(context).pop(const _Pick(_Action.select)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Outline(
                    label: 'Manage',
                    onTap: () =>
                        Navigator.of(context).pop(const _Pick(_Action.manage)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Outline(
                    label: 'Add a vehicle',
                    icon: LucideIcons.plus,
                    onTap: () =>
                        Navigator.of(context).pop(const _Pick(_Action.add)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.on,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PbRadii.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: PbColors.backdrop,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: PbColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PbText.input.copyWith(fontSize: 15.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: PbText.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                on ? LucideIcons.circleCheck : LucideIcons.circle,
                size: 22,
                color: on ? PbColors.ink : PbColors.line,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Outline extends StatelessWidget {
  const _Outline({required this.label, required this.onTap, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: PbColors.ink, width: 1.5),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: PbColors.ink),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: PbText.chip.copyWith(fontSize: 14.5, color: PbColors.ink),
          ),
        ],
      ),
    );
  }
}
