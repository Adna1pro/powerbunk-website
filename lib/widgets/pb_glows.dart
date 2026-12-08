// lib/widgets/pb_glows.dart
import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';

/// Two soft brand glows (orange, purple) in the top-right corner,
/// with [child] drawn on top.
class PbGlowBackdrop extends StatelessWidget {
  const PbGlowBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -130,
          right: -110,
          child: _Glow(PbColors.yellow.withAlpha(26), 340),
        ),
        Positioned(
          top: -90,
          right: 50,
          child: _Glow(PbColors.blue.withAlpha(23), 290),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow(this.color, this.size);

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      ),
    );
  }
}