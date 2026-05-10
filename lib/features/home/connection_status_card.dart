import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design_system/tokens.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';

/// Debug surface that proves BLE data flow end-to-end before any real UI
/// work lands (turn 2+). Shows the device's connection state, the live
/// angle reading to one decimal, and the latest battery percentage.
///
/// Disposable on its way out — once the real Home screen lands we drop
/// this card. Keep the providers it watches stable; downstream screens
/// will use the same ones.
class ConnectionStatusCard extends ConsumerWidget {
  const ConnectionStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionAsync = ref.watch(connectionStateProvider);
    final angleAsync = ref.watch(angleStreamProvider);
    final batteryAsync = ref.watch(batteryLevelProvider);

    final connection =
        connectionAsync.valueOrNull ?? BleConnectionState.disconnected;
    final dotColor = switch (connection) {
      BleConnectionState.connected => SsColors.signalGood,
      BleConnectionState.connecting ||
      BleConnectionState.disconnecting =>
        SsColors.signalWarn,
      BleConnectionState.disconnected => SsColors.signalBad,
    };
    final connectionLabel = switch (connection) {
      BleConnectionState.disconnected => 'Disconnected',
      BleConnectionState.connecting => 'Connecting…',
      BleConnectionState.connected => 'Connected',
      BleConnectionState.disconnecting => 'Disconnecting…',
    };

    final angleText = angleAsync.when(
      data: (deg) => '${deg.toStringAsFixed(1)}°',
      loading: () => '—',
      error: (_, _) => '—',
    );
    final batteryText = batteryAsync.when(
      data: (pct) => '$pct%',
      loading: () => '—',
      error: (_, _) => '—',
    );

    return Container(
      decoration: BoxDecoration(
        color: SsColors.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: Border.all(color: SsColors.hairline),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: SsSpacing.s4_5,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Dot(color: dotColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sherpa S1 · $connectionLabel',
                  style: const TextStyle(
                    fontSize: SsFontSize.body,
                    fontWeight: FontWeight.w500,
                    color: SsColors.ink,
                  ),
                ),
              ),
              Text(
                batteryText,
                style: TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink2,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: SsColors.hairline),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Angle',
                style: TextStyle(
                  fontSize: SsFontSize.kicker,
                  fontWeight: FontWeight.w600,
                  color: SsColors.inkMuted,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.kicker, SsFontSize.kicker),
                ),
              ),
              const Spacer(),
              Text(
                angleText,
                style: TextStyle(
                  fontSize: SsFontSize.numMd,
                  fontWeight: FontWeight.w600,
                  color: SsColors.steelDeep,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.numMd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
