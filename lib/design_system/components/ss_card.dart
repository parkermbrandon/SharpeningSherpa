import 'package:flutter/material.dart';

import '../tokens.dart';

/// Standard surface card: parchment-on-parchment with a hairline border.
/// Pass [padding] to add interior gutter; defaults to no padding so list
/// cards (which manage their own row padding) can use it as a frame.
class SsCard extends StatelessWidget {
  const SsCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = SsRadius.card,
    this.color = SsColors.surface,
    this.border = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: SsColors.hairline) : null,
      ),
      child: child,
    );
  }
}
