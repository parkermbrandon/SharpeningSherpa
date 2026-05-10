import 'package:flutter/material.dart';

import 'design_system/theme.dart';
import 'routing/app_router.dart';

/// Root widget. Wraps `MaterialApp.router` with the Sherpa light theme
/// and the go_router instance from `routing/app_router.dart`.
class SharpeningSherpaApp extends StatefulWidget {
  const SharpeningSherpaApp({super.key});

  @override
  State<SharpeningSherpaApp> createState() => _SharpeningSherpaAppState();
}

class _SharpeningSherpaAppState extends State<SharpeningSherpaApp> {
  late final _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sharpening Sherpa',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      routerConfig: _router,
    );
  }
}
