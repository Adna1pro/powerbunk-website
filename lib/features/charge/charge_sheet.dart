import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/features/charge/charge_models.dart';
import 'package:powerbunkhost/features/charge/charge_widgets.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/features/charge/charge_filters.dart';
import 'package:powerbunkhost/models/home_data.dart';
import 'package:powerbunkhost/models/station.dart';
import 'package:powerbunkhost/widgets/charger_status_badge.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:powerbunkhost/widgets/saved_widgets.dart';

/// The "Chargers nearby" sheet: Saved toggle, loading / error / empty
/// states, and the list. It only draws things. The Charge tab decides
/// what to pass in.
class ChargeSheet extends StatelessWidget {
  const ChargeSheet({
    super.key,
    required this.scrollController,
    required this.data,
    required this.items,
    required this.showSaved,
    required this.savedCount,
    required this.savedRows,
    required this.hasOrigin,
    required this.stationsLoading,
    required this.stationsError,
    required this.stationCount,
    required this.listLimit,
    required this.originIsMe,
    required this.selectedId,
    required this.onModeChanged,
    required this.onRetry,
    required this.onFocusCharger,
    required this.onOpenCharger,
    required this.onPickStation,
    required this.onAdd,
  });

  final ScrollController scrollController;
  final HomeData data;
  final List<NearItem> items;
  final bool showSaved;
  final int savedCount;

  /// The rows of the "Saved" view (built by the Charge tab).
  final List<Widget> savedRows;

  /// False until the first station search has a centre point.
  final bool hasOrigin;
  final bool stationsLoading;
  final bool stationsError;

  /// How many public stations are in view (before the list limit).
  final int stationCount;
  final int listLimit;
  final bool originIsMe;
  final String? selectedId;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onRetry;
  final ValueChanged<Charger> onFocusCharger;
  final ValueChanged<Charger> onOpenCharger;
  final ValueChanged<StationHit> onPickStation;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [
      const ChargeSheetHandle(),
      const SizedBox(height: 14),
    ];

    children.add(SheetModeChips(
      showSaved: showSaved,
      savedCount: savedCount,
      onChanged: onModeChanged,
    ));
    children.add(const SizedBox(height: 14));

    if (showSaved) {
      children.addAll(savedRows);
    } else if (!hasOrigin || (stationsLoading && items.isEmpty)) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Column(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: PbColors.blue,
              ),
            ),
            SizedBox(height: 12),
            Text('Finding chargers near you…', style: PbText.body),
          ],
        ),
      ));
    } else if (stationsError && items.isEmpty) {
      children.addAll([
        const SizedBox(height: 16),
        const Text(
          "Couldn't load nearby chargers",
          textAlign: TextAlign.center,
          style: PbText.cardTitle,
        ),
        const SizedBox(height: 6),
        const Text(
          'Check your connection and try again.',
          textAlign: TextAlign.center,
          style: PbText.body,
        ),
        const SizedBox(height: 20),
        PbButton(
          label: 'Try again',
          icon: LucideIcons.refreshCw,
          gradient: true,
          onPressed: onRetry,
        ),
      ]);
    } else {
      children.add(Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Expanded(
            child: Text(
              'Chargers nearby',
              style: TextStyle(
                fontFamily: PbText.family,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: PbColors.indigo,
              ),
            ),
          ),
          if (stationsLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: PbColors.blue,
              ),
            )
          else
            Text(
              stationCount > listLimit
                  ? 'Nearest $listLimit in view'
                  : '${items.length} in view',
              style: PbText.bodySmall,
            ),
        ],
      ));
      children.add(Text(
        originIsMe
            ? 'Nearest first, from your location'
            : 'Nearest first, from the map centre',
        style: PbText.bodySmall,
      ));
      children.add(const SizedBox(height: 14));

      if (items.isEmpty) {
        children.addAll([
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: PbColors.yellow,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.zap, size: 28, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No chargers in this area',
            textAlign: TextAlign.center,
            style: PbText.cardTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Move or zoom the map, or list your own charger.',
            textAlign: TextAlign.center,
            style: PbText.body,
          ),
          const SizedBox(height: 20),
        ]);
      } else {
        for (int i = 0; i < items.length; i++) {
          final NearItem it = items[i];
          final Charger? c = it.charger;
          if (c != null) {
            children.add(ChargeRowCard(
              number: i + 1,
              mine: true,
              name: c.displayName(data.firstName),
              subtitle: [
                if (c.locality.isNotEmpty) c.locality,
                fmtKm(it.km),
              ].join(' · '),
              badge: ChargerStatusBadge(charger: c),
              selected: c.id == selectedId,
              onTap: () => onFocusCharger(c),
              onOpen: () => onOpenCharger(c),
            ));
          } else {
            final StationHit h = it.hit!;
            final Station s = h.station;
            children.add(ChargeRowCard(
              number: i + 1,
              mine: false,
              name: s.name,
              subtitle: [
                fmtKm(it.km),
                if (s.powerLabel != null) s.powerLabel!,
                if (isUnverifiedStation(s)) 'Unverified',
                if (s.ports > 0)
                  '${s.ports} ${s.ports == 1 ? 'port' : 'ports'}',
              ].join(' · '),
              badge: const ChargePill(text: 'Public station'),
              selected: s.id == selectedId,
              onTap: () => onPickStation(h),
              onOpen: () => onPickStation(h),
            ));
          }
          children.add(const SizedBox(height: 12));
        }
      }
      children.add(ChargeAddDashed(onTap: onAdd));
    }

    return Container(
      decoration: const BoxDecoration(
        color: PbColors.white,
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(PbRadii.sheetTop)),
        boxShadow: [
          BoxShadow(
            color: Color(0x2614101F),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        children: children,
      ),
    );
  }
}