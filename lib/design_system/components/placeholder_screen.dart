import 'package:flutter/material.dart';

import '../tokens.dart';

/// Shared placeholder used by every feature screen during turn 1.
/// Future turns replace these with real screens — see `docs/turn-1-kickoff.md`.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.footer,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;

  /// Optional widget rendered below the title (e.g., the connection-status
  /// debug card on Home).
  final Widget? footer;

  /// When true, force a back button even if the screen is a tab root.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        leading: showBack ? const BackButton() : null,
        automaticallyImplyLeading: showBack,
        title: Text(
          title,
          style: TextStyle(
            fontSize: SsFontSize.h3,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
            letterSpacing:
                SsTracking.absoluteFor(SsTracking.tight1, SsFontSize.h3),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s5_5,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Text(
                title,
                style: TextStyle(
                  fontSize: SsFontSize.h1Lg,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.h1Lg),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: SsFontSize.body,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: 24),
                footer!,
              ],
              const Spacer(),
              const Text(
                'Placeholder — turn 2 wires real content.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
