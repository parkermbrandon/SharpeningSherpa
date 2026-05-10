import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Pair Sherpa S1',
      subtitle: 'Step 2 of 4 — Bluetooth pairing.',
      showBack: true,
    );
  }
}
