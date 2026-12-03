import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';

/// Segmented progress indicator. [step] is 1-based (1 of 4, 2 of 4...).
/// Place inside an Expanded in the screen header row.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $total',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: List.generate(total, (i) {
            final bool on = i < step;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                child: AnimatedContainer(
                  duration: PbMotion.card,
                  curve: PbMotion.curve,
                  height: 5,
                  decoration: BoxDecoration(
                    color: on ? PbColors.blue : PbColors.line,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}