import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/widgets/pb_wordmark.dart';

/// The Powerbunk wordmark in indigo, left aligned (no tile, no shadow).
/// [size] 88 gives a wordmark about 63 high.
class BrandBlock extends StatelessWidget {
  const BrandBlock({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: PbWordmark(
          height: (size * 0.72).roundToDouble(),
          color: PbColors.indigo,
        ),
      ),
    );
  }
}