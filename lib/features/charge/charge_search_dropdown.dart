import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/features/charge/charge_models.dart';
import 'package:powerbunkhost/models/saved_charger.dart';

/// The list under the search bar: recent searches, or matching chargers
/// and places. It only draws things. The Charge tab decides what to pass in.
class ChargeSearchDropdown extends StatelessWidget {
  const ChargeSearchDropdown({
    super.key,
    required this.active,
    required this.query,
    required this.recents,
    required this.hits,
    required this.searching,
    required this.onClearRecents,
    required this.onRemoveRecent,
    required this.onUseRecent,
    required this.onPickHit,
    this.saved = const [],
    this.onPickSaved,
  });

  /// Saved stations, shown first when nothing is typed (like Google Maps).
  final List<SavedCharger> saved;
  final ValueChanged<SavedCharger>? onPickSaved;

  /// True while the search box has focus or voice is listening.
  final bool active;

  /// What is typed in the box (already trimmed).
  final String query;
  final List<String> recents;

  /// My chargers + Google places that match [query].
  final List<SearchHit> hits;

  /// True while a Google search is still running.
  final bool searching;
  final VoidCallback onClearRecents;
  final ValueChanged<String> onRemoveRecent;
  final ValueChanged<String> onUseRecent;
  final ValueChanged<SearchHit> onPickHit;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();

    final List<Widget> rows = [];

    if (query.isEmpty) {
      if (recents.isEmpty && saved.isEmpty) return const SizedBox.shrink();
      if (saved.isNotEmpty) {
        rows.add(
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 6, 6),
            child: Text(
              'Saved',
              style: TextStyle(
                fontFamily: PbText.family,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: PbColors.muted,
              ),
            ),
          ),
        );
        for (final SavedCharger s in saved.take(3)) {
          rows.add(
            _DropdownRow(
              icon: LucideIcons.bookmark,
              iconColor: PbColors.ink,
              title: s.name,
              subtitle: s.address,
              onTap: () => onPickSaved?.call(s),
            ),
          );
        }
      }
      if (recents.isNotEmpty) {
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 2),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent searches',
                    style: TextStyle(
                      fontFamily: PbText.family,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: PbColors.muted,
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClearRecents,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Clear', style: PbText.link),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      for (final String r in recents) {
        rows.add(
          _DropdownRow(
            icon: LucideIcons.history,
            iconColor: PbColors.muted,
            title: r,
            onTap: () => onUseRecent(r),
            trailing: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onRemoveRecent(r),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(LucideIcons.x, size: 16, color: PbColors.muted),
              ),
            ),
          ),
        );
      }
    } else if (hits.isEmpty) {
      if (query.length < 3 || searching) return const SizedBox.shrink();
      rows.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No places found. Try another name.',
            style: PbText.bodySmall,
          ),
        ),
      );
    } else {
      for (final SearchHit h in hits) {
        final bool mine = h.charger != null;
        rows.add(
          _DropdownRow(
            icon: mine ? LucideIcons.zap : LucideIcons.mapPin,
            iconColor: mine ? PbColors.yellow : PbColors.blue,
            title: h.title,
            subtitle: h.subtitle,
            onTap: () => onPickHit(h),
          ),
        );
      }
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: PbColors.line, spreadRadius: 1)],
      ),
      child: Column(children: rows),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  const _DropdownRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle = '',
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: PbColors.line)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: PbText.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: PbColors.indigo,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: PbText.family,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PbColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
