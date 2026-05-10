import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';
import 'connection_status_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Home',
      subtitle: 'Connection check below confirms BLE flow end-to-end.',
      footer: ConnectionStatusCard(),
    );
  }
}
