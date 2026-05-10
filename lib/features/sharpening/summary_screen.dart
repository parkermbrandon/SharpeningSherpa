import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Session summary',
      subtitle: 'Recap for $sessionId.',
      showBack: true,
    );
  }
}
