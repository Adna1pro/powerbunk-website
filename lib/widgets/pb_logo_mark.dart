import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/brand.dart';
import 'package:powerbunkhost/core/tokens.dart';

/// The colour PB monogram inside a white circle. Tappable when [onTap] is set.
class PbLogoMark extends StatelessWidget {
  const PbLogoMark({super.key, this.size = 40, this.onTap});

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: 'About Powerbunk',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.13),
          decoration: BoxDecoration(
            color: PbColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: PbColors.line),
          ),
          child: Image.asset(kLogoMark, fit: BoxFit.contain),
        ),
      ),
    );
  }
}