import 'package:flutter/material.dart';

import '../tokens.dart';

/// Section header used on Home and (soon) Knife detail. Title + optional
/// trailing affordance (e.g., "See all").
class SsSectionHeader extends StatelessWidget {
  const SsSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailing,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: SsFontSize.h3,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailing,
            behavior: HitTestBehavior.opaque,
            child: Text(
              trailing!,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w500,
                color: SsColors.steelDeep,
              ),
            ),
          ),
      ],
    );
  }
}
