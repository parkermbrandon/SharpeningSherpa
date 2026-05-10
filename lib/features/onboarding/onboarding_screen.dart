import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Onboarding',
      subtitle: 'Welcome to Sharpening Sherpa.',
    );
  }
}
