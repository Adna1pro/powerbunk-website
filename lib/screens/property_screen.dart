import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/state/onboarding_state.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:powerbunkhost/widgets/pb_footer.dart';
import 'package:powerbunkhost/widgets/pb_header.dart';
import 'package:powerbunkhost/widgets/progress_bar.dart';
import 'package:powerbunkhost/widgets/selection_card.dart';
import 'package:provider/provider.dart';

class PropertyScreen extends StatelessWidget {
  const PropertyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<OnboardingState>();

    return Scaffold(
      backgroundColor: PbColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PbHeader(
                      onBack: s.back,
                      center: const ProgressBar(step: 1),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'What type of property do you have?',
                      style: PbText.h1,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose the option that best describes your space.',
                      style: PbText.body,
                    ),
                    SelectionCard(
                      imageAsset: 'assets/house.jpg',
                      imageAlignment: const Alignment(0, 0.1), // center 55%
                      title: 'Individual Host',
                      description:
                      'List your home charger and earn from your parking space.',
                      selected: s.property == PropertyType.individual,
                      onTap: () => s.selectProperty(PropertyType.individual),
                    ),
                    SelectionCard(
                      imageAsset: 'assets/restaurant.jpg',
                      title: 'Commercial Host',
                      description:
                      'List chargers at your business, restaurant or property.',
                      selected: s.property == PropertyType.commercial,
                      onTap: () => s.selectProperty(PropertyType.commercial),
                    ),
                  ],
                ),
              ),
            ),
            PbFooter(
              visible: s.property != null,
              child: PbButton(
                label: 'Continue',
                onPressed: () => s.goTo(OnboardingStep.facility),
              ),
            ),
          ],
        ),
      ),
    );
  }
}