import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

class AddKnifeScreen extends StatelessWidget {
  const AddKnifeScreen({super.key, this.editingKnifeId});

  final String? editingKnifeId;

  @override
  Widget build(BuildContext context) {
    final editing = editingKnifeId != null;
    return PlaceholderScreen(
      title: editing ? 'Edit knife' : 'New knife',
      subtitle: editing ? 'Editing $editingKnifeId.' : 'Add a knife.',
      showBack: true,
    );
  }
}
