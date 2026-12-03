import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';

/// Card shown while a route is on the map: where to, how long, how far,
/// and a "Start" button that opens Google Maps for turn-by-turn.
class RouteCard extends StatelessWidget {
  const RouteCard({
    super.key,
    required this.title,
    required this.summary,
    required this.loading,
    required this.onStart,
    required this.onClose,
  });

  final String title;

  /// e.g. "12 min · 5.4 km" (null while loading).
  final String? summary;
  final bool loading;
  final VoidCallback onStart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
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
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PbText.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      if (loading)
                        const Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PbColors.blue,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('Finding the best route…',
                                style: PbText.body),
                          ],
                        )
                      else
                        Text(
                          summary ?? '',
                          style: const TextStyle(
                            fontFamily: PbText.family,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: PbColors.indigo,
                          ),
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
          if (!loading) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PbButton(
                label: 'Start in Google Maps',
                icon: LucideIcons.navigation,
                gradient: true,
                onPressed: onStart,
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 8, 8, 0),
              child: Text(
                'Drive time without live traffic.',
                style: TextStyle(
                  fontFamily: PbText.family,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: PbColors.muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}