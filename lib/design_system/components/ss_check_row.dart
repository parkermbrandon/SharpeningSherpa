import 'package:flutter/material.dart';

import '../tokens.dart';

/// A row with a checkbox, label, optional sub-text, and an optional
/// trailing widget. Tappable anywhere in the row. Used by Pre-session
/// for the grit checklist; sized to drop into [SsListCard].
class SsCheckRow extends StatelessWidget {
  const SsCheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.sub,
    this.trailing,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: checked ? SsColors.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(SsRadius.tight),
                border: Border.all(
                  color: checked ? SsColors.ink : SsColors.hairline2,
                  width: 1.5,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check,
                      size: 16, color: SsColors.parchment)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: SsFontSize.body,
                      fontWeight: FontWeight.w600,
                      color: SsColors.ink,
                    ),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub!,
                      style: const TextStyle(
                        fontSize: SsFontSize.caption,
                        color: SsColors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
