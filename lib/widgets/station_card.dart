import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';

/// Card for a public charging station: name, address, power, connectors,
/// ports, operator, distance, Save / Share / Report, Directions, and the
/// Open Charge Map credit.
class StationCard extends StatelessWidget {
  const StationCard({
    super.key,
    required this.station,
    required this.distance,
    required this.saved,
    required this.savedText,
    required this.onClose,
    required this.onDirections,
    required this.onSave,
    required this.onShare,
    required this.onReport,
  });

  final Station station;
  final String distance;

  /// true = the host saved this station.
  final bool saved;

  /// Tag and label of the saved station, e.g. "Home · near the mall".
  final String savedText;
  final VoidCallback onClose;
  final VoidCallback onDirections;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final Station s = station;
    final String? op = s.operator;
    final bool hasOp =
        op != null && op.isNotEmpty && !op.toLowerCase().contains('unknown');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314101F),
            blurRadius: 20,
            offset: Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: PbText.family,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: PbColors.indigo,
                        ),
                      ),
                      if (s.address.isNotEmpty)
                        Text(
                          s.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PbText.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(LucideIcons.x, size: 18, color: PbColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(icon: LucideIcons.mapPin, text: distance),
                if (s.powerLabel != null)
                  _Chip(icon: LucideIcons.zap, text: s.powerLabel!),
                if (s.connectors.isNotEmpty)
                  _Chip(icon: LucideIcons.plug, text: s.connectorsLabel),
                if (s.ports > 0)
                  _Chip(
                    icon: LucideIcons.layoutGrid,
                    text: '${s.ports} ${s.ports == 1 ? 'port' : 'ports'}',
                  ),
                if (hasOp) _Chip(icon: LucideIcons.building2, text: op),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActionPill(
                  icon: LucideIcons.bookmark,
                  text: saved
                      ? (savedText.isEmpty ? 'Saved' : 'Saved · $savedText')
                      : 'Save',
                  active: saved,
                  onTap: onSave,
                ),
                _ActionPill(
                  icon: LucideIcons.share2,
                  text: 'Share',
                  onTap: onShare,
                ),
                _ActionPill(
                  icon: LucideIcons.flag,
                  text: 'Report',
                  onTap: onReport,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PbButton(
              label: 'Directions',
              icon: LucideIcons.navigation,
              gradient: true,
              onPressed: onDirections,
            ),
          ),
          if (s.isOpenChargeMap)
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 8, 8, 0),
              child: Text(
                'Data from Open Charge Map (openchargemap.org)',
                style: TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: PbColors.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: PbColors.purpleTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: PbColors.blue),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: PbText.family,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: PbColors.indigo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined button-like pill: Save / Share / Report. [active] = filled.
class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.text,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active ? PbColors.purpleTint : PbColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? PbColors.blue : PbColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: PbColors.blue),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: PbText.family,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PbColors.indigo,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}