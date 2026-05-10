import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class SharpenScreen extends StatelessWidget {
  const SharpenScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Sharpen',
      subtitle: 'Live sharpening for $knifeId.',
      showBack: true,
    );
  }
}
