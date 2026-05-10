import 'package:flutter/material.dart';

import '../tokens.dart';

class SsErrorBanner extends StatelessWidget {
  const SsErrorBanner({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.badTint32,
        borderRadius: BorderRadius.circular(SsRadius.md2),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.signalBad,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
