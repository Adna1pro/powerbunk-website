// lib/features/phase2/widgets/onboarding_progress.dart
import 'package:flutter/material.dart';
import '../../../core/theme/tokens.dart';

/// 7-segment progress bar (named to avoid clashing with Flutter's ProgressIndicator).
class OnboardingProgress extends StatelessWidget {
  final int step;
  const OnboardingProgress({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: i == 6 ? 0 : 5),
            decoration: BoxDecoration(
              gradient: i < step ? Tk.cta : null,
              color: i < step ? null : Tk.border,
              borderRadius: BorderRadius.circular(Tk.rPill),
            ),
          ),
        ),
    ]);
  }
}
