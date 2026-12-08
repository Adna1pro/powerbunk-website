// lib/features/phase2/widgets/ev_illustration.dart
import 'package:flutter/material.dart';
import '../../../core/assets/asset_registry.dart';
import '../../../core/theme/tokens.dart';

class EvIllustration extends StatelessWidget {
  const EvIllustration({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 160,
    child: Center(
      child: Stack(alignment: Alignment.center, children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Tk.primary.withValues(alpha: 0.08),
          ),
        ),
        AssetRegistry.image('ev_charging', height: 150),
      ]),
    ),
  );
}