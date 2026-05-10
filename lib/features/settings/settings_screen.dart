import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Settings',
      subtitle: 'Account, device, preferences.',
    );
  }
}
