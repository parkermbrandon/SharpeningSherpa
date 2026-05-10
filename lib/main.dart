import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/knives/knives_fixtures.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: seededRepositoryOverrides(),
      child: const SharpeningSherpaApp(),
    ),
  );
}
