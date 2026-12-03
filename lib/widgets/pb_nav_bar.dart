import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';

/// Host / Charge / Support bar. A gradient indicator slides under the
/// active tab.
class PbNavBar extends StatelessWidget {
  const PbNavBar({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const List<(IconData, String)> _items = [
    (LucideIcons.zap, 'Host'),
    (LucideIcons.mapPin, 'Charge'),
    (LucideIcons.phone, 'Support'),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: PbColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A14101F),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SizedBox(
        height: 68,
        child: Stack(
          children: [
            // Sliding indicator: x goes -1, 0, 1 for the three tabs.
            AnimatedAlign(
              duration: PbMotion.slide,
              curve: PbMotion.curve,
              alignment: Alignment(-1.0 + index, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / 3,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 28,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      gradient: PbColors.brandGradient,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: List.generate(_items.length, (i) {
                final bool on = i == index;
                final (IconData icon, String label) = _items[i];
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: on,
                    label: label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(i),
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          end: on ? PbColors.blue : PbColors.muted,
                        ),
                        duration: PbMotion.quick,
                        builder: (context, c, _) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, size: 24, color: c),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: TextStyle(
                                fontFamily: PbText.family,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: c,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
