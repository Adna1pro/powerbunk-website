// lib/widgets/pb_screen_layout.dart
import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/widgets/pb_footer.dart';
import 'package:powerbunkhost/widgets/pb_header.dart';

/// Shared shell for onboarding screens, laid out like Phase 2:
/// back button + "Step X of N", segmented progress bar, soft brand glows,
/// title + description, scrolling content, and a pinned bottom button.
class PbScreenLayout extends StatelessWidget {
  const PbScreenLayout({
    super.key,
    required this.step,
    required this.title,
    required this.description,
    required this.child,
    this.total = 3,
    this.cta,
    this.ctaVisible = true,
    this.onBack,
    this.scrollController,
  });

  final int step;
  final int total;
  final String title;
  final String description;

  /// The screen's own content, shown under the description.
  final Widget child;

  /// Bottom button (usually a PbButton). Null = no footer.
  final Widget? cta;

  /// false slides the footer out (used before a choice is made).
  final bool ctaVisible;

  /// null hides the back button.
  final VoidCallback? onBack;

  /// Lets a screen scroll itself (e.g. to reveal new options).
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PbColors.cream,
      body: Stack(
        children: [
          // Two soft glows in the top-right corner (orange and purple).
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
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header: back button on the left, "Step X of N" on the right.
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PbSpace.screenH,
                  ),
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        onBack == null
                            ? const SizedBox(width: 44, height: 44)
                            : PbIconButton(
                          icon: Icons.arrow_back,
                          iconSize: 20,
                          label: 'Back',
                          onTap: onBack,
                        ),
                        const Spacer(),
                        Text(
                          'Step $step of $total',
                          style: PbText.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    PbSpace.screenH,
                    4,
                    PbSpace.screenH,
                    0,
                  ),
                  child: _StepBar(step: step, total: total),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      PbSpace.screenH,
                      22,
                      PbSpace.screenH,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: PbText.h1),
                        const SizedBox(height: 8),
                        Text(description, style: PbText.body),
                        child,
                      ],
                    ),
                  ),
                ),
                if (cta != null) PbFooter(visible: ctaVisible, child: cta!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented progress bar. Filled segments use the brand gradient.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $total',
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
                  gradient: on ? PbColors.brandGradient : null,
                  color: on ? null : PbColors.line,
                  borderRadius: BorderRadius.circular(PbRadii.chip),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Soft radial circle used as a background glow.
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