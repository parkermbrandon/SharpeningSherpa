import 'package:flutter/material.dart';

import '../tokens.dart';
import 'ss_card.dart';

/// List card: an [SsCard] with rows separated by hairline dividers.
/// Pass [children] as already-built rows; each row should manage its own
/// internal padding (the card itself adds no row padding).
class SsListCard extends StatelessWidget {
  const SsListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, color: SsColors.hairline));
      rows.add(children[i]);
    }
    return SsCard(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SsRadius.card),
        child: Column(children: rows),
      ),
    );
  }
}
