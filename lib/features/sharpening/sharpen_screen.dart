import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../knives/knife_repository.dart';
import 'grits.dart';

/// Minimal "smoke screen" Sharpen view per the turn-3 kickoff. Wires
/// `angleStreamProvider` to a single live readout to prove the BLE pipe
/// works end-to-end. The real arc dial / glance bar / smoothing /
/// haptics / keep-awake / band-status / pause / lost-connection
/// treatment ships in its own dedicated turn.
class SharpenScreen extends ConsumerWidget {
  const SharpenScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final dotColor = connection == BleConnectionState.connected
        ? SsColors.signalGood
        : SsColors.signalBad;
    final knife = knivesAsync.valueOrNull
        ?.where((k) => k.id == knifeId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        // Back pops to Pre-session (Calibration was pushReplaced) so the
        // user can reconfigure. End (below) clears the whole session stack
        // to Home — different intents, intentionally different routes.
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              knife?.name ?? 'Sharpening',
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${kGrits.first.label} · left side',
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Brass tint signals "informational placeholder", not an error.
            // The real Sharpen view replaces this whole surface in a later turn.
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: SsColors.brassTint,
                borderRadius: BorderRadius.circular(SsRadius.md2),
              ),
              child: const Text(
                'Smoke-screen Sharpen — full live view ships in a later turn.',
                style: TextStyle(
                  fontSize: SsFontSize.bodySm,
                  color: SsColors.brassInk,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Expanded(
              child: Center(child: _LiveAngle()),
            ),
            _StatsRow(target: knife?.targetAngle),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SsColors.parchment,
                  foregroundColor: SsColors.signalBad,
                  side: const BorderSide(color: SsColors.hairline2),
                  elevation: 0,
                ),
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('End'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _LiveAngle extends ConsumerWidget {
  const _LiveAngle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final angleAsync = ref.watch(angleStreamProvider);
    final value = angleAsync.valueOrNull;
    final text = value == null ? '—' : value.toStringAsFixed(1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SsKicker('Live bevel'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: SsFontSize.num2xl,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
                fontFamily: SsFontFamily.mono,
                fontFeatures: SsFontFamily.monoFeatures,
                letterSpacing: SsTracking.absoluteFor(
                    SsTracking.tight3, SsFontSize.num2xl),
                height: 1.0,
              ),
            ),
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                '°',
                style: TextStyle(
                  fontSize: SsFontSize.h2,
                  color: SsColors.inkMuted,
                  fontFamily: SsFontFamily.mono,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.target});
  final double? target;

  @override
  Widget build(BuildContext context) {
    final targetText = target == null
        ? '—'
        : target!.truncateToDouble() == target
            ? target!.toStringAsFixed(0)
            : target!.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(label: 'TARGET', value: '$targetText°'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'STROKES', value: '—'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'TIME', value: '—'),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: SsFontSize.label,
              fontWeight: FontWeight.w600,
              color: SsColors.inkMuted,
              letterSpacing:
                  SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.label),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
              fontFamily: SsFontFamily.mono,
            ),
          ),
        ],
      ),
    );
  }
}
