import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class PreSessionScreen extends StatelessWidget {
  const PreSessionScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Pre-session',
      subtitle: 'Confirm angle & grits for $knifeId.',
      showBack: true,
    );
  }
}
