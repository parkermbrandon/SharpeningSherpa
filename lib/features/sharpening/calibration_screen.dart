import 'package:flutter/material.dart';

import '../../design_system/components/placeholder_screen.dart';

/// Whether calibration was launched from inside a session or as a
/// standalone flow from Settings → Recalibrate device. The flow guidance
/// in `design/flow.md` § Journey 5 makes this distinction load-bearing
/// for the post-stable transition.
enum CalibrationMode { session, standalone }

class CalibrationScreen extends StatelessWidget {
  const CalibrationScreen({
    super.key,
    required this.mode,
    this.knifeId,
  });

  final CalibrationMode mode;
  final String? knifeId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Calibration',
      subtitle: mode == CalibrationMode.session
          ? 'Level the blade for $knifeId.'
          : 'Recalibrate the device.',
      showBack: true,
    );
  }
}
