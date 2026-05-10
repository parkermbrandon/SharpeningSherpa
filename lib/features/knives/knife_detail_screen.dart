import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class KnifeDetailScreen extends StatelessWidget {
  const KnifeDetailScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Knife detail',
      subtitle: 'Profile for $knifeId.',
      showBack: true,
    );
  }
}
