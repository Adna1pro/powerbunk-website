// lib/screens/property_screen.dart
import 'package:flutter/material.dart';
import 'package:powerbunkhost/state/onboarding_state.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:powerbunkhost/widgets/pb_screen_layout.dart';
import 'package:powerbunkhost/widgets/selection_card.dart';
import 'package:provider/provider.dart';

class PropertyScreen extends StatelessWidget {
  const PropertyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<OnboardingState>();

    return PbScreenLayout(
      step: 1,
      title: 'What type of property do you have?',
      description: 'Choose the option that best describes your space.',
      onBack: s.back,
      ctaVisible: s.property != null,
      cta: PbButton(
        label: 'Continue',
        onPressed: () => s.goTo(OnboardingStep.facility),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectionCard(
            imageAsset: 'assets/house.jpg',
            imageAlignment: const Alignment(0, 0.1),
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
    );
  }
}