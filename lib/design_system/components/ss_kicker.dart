import 'package:flutter/material.dart';

import '../tokens.dart';

/// Uppercase, tracked label — the "kicker" pattern that appears above
/// every section title and inside hero cards. Use when a section needs
/// a quiet over-title.
class SsKicker extends StatelessWidget {
  const SsKicker(this.text, {super.key, this.color = SsColors.inkMuted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: SsFontSize.kicker,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing:
            SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.kicker),
      ),
    );
  }
}
