import 'package:flutter/material.dart';

import '../tokens.dart';

class SsFilterChip extends StatelessWidget {
  const SsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? SsColors.ink : Colors.transparent,
          border: selected ? null : Border.all(color: SsColors.hairline2),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: SsFontSize.bodySm,
            fontWeight: FontWeight.w500,
            color: selected ? SsColors.parchment : SsColors.ink2,
          ),
        ),
      ),
    );
  }
}
