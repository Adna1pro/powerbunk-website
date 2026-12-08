// lib/widgets/charger_status_badge.dart
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/charger.dart';

/// Status pill. Live is solid black with white text; every other status
/// is light grey with black text. A check means passed review, a clock
/// means still in review.
class ChargerStatusBadge extends StatelessWidget {
  const ChargerStatusBadge({super.key, required this.charger});

  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final bool live = charger.stage == ChargerStage.live;
    final Color bg = live ? PbColors.ink : PbColors.backdrop;
    final Color fg = live ? PbColors.white : PbColors.ink;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PbRadii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(charger.isApproved ? LucideIcons.check : LucideIcons.clock,
              size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            charger.statusLabel,
            style: PbText.chip.copyWith(fontSize: 12, color: fg),
          ),
        ],
      ),
    );
  }
}