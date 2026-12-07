// lib/features/phase2/widgets/secondary_button.dart
import 'package:flutter/material.dart';
import '../../../core/theme/tokens.dart';

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const SecondaryButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: Tk.primary,
          minimumSize: const Size(0, 48),
          textStyle: Ts.cardTitle,
        ),
        child: Text(label),
      );
}
