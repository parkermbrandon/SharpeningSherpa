import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../design_system/components/ss_arc_dial.dart';
import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_glance_bar.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../knives/knife_repository.dart';
import 'angle_smoother.dart';
import 'grits.dart';
import 'session_clock.dart';
import 'sharpen_constants.dart';

/// Live Sharpen view. Renders the arc dial, glance bar, stats, and
/// action row, and owns the session-local state (smoother, clock,
/// paused / lost flags). End → Home; back → Pre-session (kept from
/// the smoke screen). The in-flight session holder + Summary handoff
/// land in turn 5.
class SharpenScreen extends ConsumerStatefulWidget {
  const SharpenScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  ConsumerState<SharpenScreen> createState() => _SharpenScreenState();
}

class _SharpenScreenState extends ConsumerState<SharpenScreen>
    with SingleTickerProviderStateMixin {
  late final AngleSmoother _smoother;
  late final SessionClock _clock;
  late final Ticker _ticker;

  ProviderSubscription<AsyncValue<double>>? _angleSub;
  ProviderSubscription<AsyncValue<BleConnectionState>>? _connSub;

  DateTime? _lastSampleAt;
  bool _isPaused = false;
  bool _isLost = false;
  double? _smoothedDeg;
  double? _rawDeg;
  bool? _inBand;
  DateTime? _lastHapticAt;

  // Drives elapsed-time text rebuilds (and the lost-conn gap check).
  // Bumped each ticker frame so the build closure observes a new value
  // and re-formats the elapsed Duration.
  int _tickFrame = 0;

  @override
  void initState() {
    super.initState();
    _smoother = AngleSmoother(alpha: kEmaAlpha);
    _clock = SessionClock(startedAt: DateTime.now());
    _ticker = createTicker(_onFrame)..start();
    WakelockPlus.enable();

    _angleSub = ref.listenManual<AsyncValue<double>>(
      angleStreamProvider,
      (prev, next) {
        final raw = next.valueOrNull;
        if (raw != null) _onAngle(raw);
      },
    );
    _connSub = ref.listenManual<AsyncValue<BleConnectionState>>(
      connectionStateProvider,
      (prev, next) {
        final state = next.valueOrNull;
        if (state == BleConnectionState.disconnected ||
            state == BleConnectionState.disconnecting) {
          _enterLost();
        }
      },
    );
  }

  @override
  void dispose() {
    _angleSub?.close();
    _connSub?.close();
    _ticker.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  void _onFrame(Duration _) {
    if (!mounted) return;
    final now = DateTime.now();
    final last = _lastSampleAt;
    if (last != null &&
        !_isLost &&
        now.difference(last) > kLostConnSampleGap) {
      _enterLost();
      return;
    }
    setState(() => _tickFrame++);
  }

  void _onAngle(double raw) {
    final now = DateTime.now();
    _lastSampleAt = now;

    if (_isLost) {
      // Auto-recovery: first fresh sample (or reconnect event) clears
      // lost state. Only resume the clock if the user wasn't separately
      // paused — pause and lost are independent sources.
      _isLost = false;
      if (!_isPaused) _clock.resume(now);
    }
    if (_isPaused) {
      // Frozen visuals: keep _smoothedDeg / _rawDeg at their last values
      // so the dial reads "frozen at last-known".
      setState(() {});
      return;
    }

    final smoothed = _smoother.update(raw);
    final target = _targetDeg();
    final nowInBand = (raw - target).abs() <= kToleranceDeg;
    final prevInBand = _inBand;
    final lastHaptic = _lastHapticAt;

    if (prevInBand != null &&
        nowInBand != prevInBand &&
        (lastHaptic == null ||
            now.difference(lastHaptic) > kHapticDebounce)) {
      HapticFeedback.mediumImpact();
      _lastHapticAt = now;
    }

    setState(() {
      _smoothedDeg = smoothed;
      _rawDeg = raw;
      _inBand = nowInBand;
    });
  }

  void _enterLost() {
    if (_isLost) return;
    final now = DateTime.now();
    setState(() {
      _isLost = true;
      // Pause the clock if the user wasn't already paused. SessionClock
      // doesn't model multiple pause sources, so symmetric guarding
      // here + in _onAngle keeps it consistent.
      if (!_isPaused) _clock.pause(now);
    });
  }

  void _togglePause() {
    if (_isLost) return; // Inert while lost — see kickoff §4.
    final now = DateTime.now();
    setState(() {
      if (_isPaused) {
        _isPaused = false;
        _clock.resume(now);
        WakelockPlus.enable();
      } else {
        _isPaused = true;
        _clock.pause(now);
        WakelockPlus.disable();
      }
    });
  }

  double _targetDeg() {
    final knives = ref.read(knivesProvider).valueOrNull;
    final knife = knives?.where((k) => k.id == widget.knifeId).firstOrNull;
    return knife?.targetAngle ?? 20.0;
  }

  SsDialState _dialState() {
    if (_isLost) return SsDialState.lost;
    if (_isPaused) return SsDialState.paused;
    final raw = _rawDeg;
    final target = _targetDeg();
    if (raw == null) return SsDialState.inBand; // pre-first-sample default
    if ((raw - target).abs() <= kToleranceDeg) return SsDialState.inBand;
    return raw > target ? SsDialState.tooSteep : SsDialState.tooShallow;
  }

  @override
  Widget build(BuildContext context) {
    final knivesAsync = ref.watch(knivesProvider);
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final knife = knivesAsync.valueOrNull
        ?.where((k) => k.id == widget.knifeId)
        .firstOrNull;
    final dotColor = connection == BleConnectionState.connected
        ? SsColors.signalGood
        : SsColors.signalBad;

    final target = _targetDeg();
    final smoothed = _smoothedDeg ?? target;
    final raw = _rawDeg ?? target;
    final state = _dialState();

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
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
            child: GestureDetector(
              onLongPress: kDebugMode ? _debugSimulateLost : null,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 28,
                alignment: Alignment.center,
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
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (_isLost)
                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: SsSpacing.s4_5),
                  child: _LostConnBanner(),
                ),
              const SizedBox(height: 4),
              Expanded(
                child: Column(
                  children: [
                    SsArcDial(
                      currentDeg: smoothed,
                      targetDeg: target,
                      toleranceDeg: kToleranceDeg,
                      rawDeg: raw,
                      state: state,
                      onTap: _isLost ? null : _togglePause,
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: SsSpacing.s5_5),
                      child: SsGlanceBar(
                        currentDeg: smoothed,
                        targetDeg: target,
                        toleranceDeg: kToleranceDeg,
                        state: state,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: SsSpacing.s4_5),
                child: _StatsRow(
                  target: target,
                  elapsed: _clock.elapsed(DateTime.now()),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: SsSpacing.s4_5),
                child: _ActionRow(
                  isPaused: _isPaused,
                  isLost: _isLost,
                  onPauseResume: _togglePause,
                  onEnd: () => context.go(AppRoutes.home),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
          if (_isPaused && !_isLost)
            Positioned.fill(
              child: Center(child: _ResumeOverlay(onResume: _togglePause)),
            ),
        ],
      ),
    );
  }

  /// Debug-only: simulate a 3-second connection drop. Reachable only via
  /// long-press on the connection dot; gated by [kDebugMode] so it
  /// disappears in release builds.
  Future<void> _debugSimulateLost() async {
    final service = ref.read(bleServiceProvider);
    await service.disconnect();
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    await service.connect();
  }
}

class _LostConnBanner extends StatelessWidget {
  const _LostConnBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.parchment,
        borderRadius: BorderRadius.circular(SsRadius.md2),
        border: Border.all(color: SsColors.hairline2),
      ),
      child: Row(
        children: [
          const Icon(Icons.bluetooth_disabled,
              size: 18, color: SsColors.signalBad),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Connection lost',
                  style: TextStyle(
                    fontSize: SsFontSize.bodySm,
                    fontWeight: FontWeight.w600,
                    color: SsColors.signalBad,
                  ),
                ),
                Text(
                  'Trying to reconnect…',
                  style: TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const _PulseDots(),
        ],
      ),
    );
  }
}

class _PulseDots extends StatefulWidget {
  const _PulseDots();
  @override
  State<_PulseDots> createState() => _PulseDotsState();
}

class _PulseDotsState extends State<_PulseDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(2, (i) {
            final phase = (_c.value + i * 0.3) % 1.0;
            final opacity = (0.3 + 0.7 * (0.5 - (phase - 0.5).abs()) * 2)
                .clamp(0.3, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: SsColors.signalBad.withValues(alpha: opacity),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ResumeOverlay extends StatelessWidget {
  const _ResumeOverlay({required this.onResume});
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onResume,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: SsColors.ink.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Resume',
            style: TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.target, required this.elapsed});
  final double target;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final targetText = target.truncateToDouble() == target
        ? target.toStringAsFixed(0)
        : target.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(label: 'TARGET', value: '$targetText°'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            const _StatCell(label: 'STROKES', value: '—'),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(label: 'TIME', value: _format(elapsed)),
          ],
        ),
      ),
    );
  }

  static String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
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
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kicker, SsFontSize.label),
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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.isPaused,
    required this.isLost,
    required this.onPauseResume,
    required this.onEnd,
  });
  final bool isPaused;
  final bool isLost;
  final VoidCallback onPauseResume;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (!isLost) ...[
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SsColors.ink,
                foregroundColor: SsColors.parchment,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: onPauseResume,
              child: Text(isPaused ? 'Resume' : 'Pause'),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SsColors.parchment,
              foregroundColor: SsColors.signalBad,
              side: const BorderSide(color: SsColors.hairline2),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onEnd,
            child: const Text('End'),
          ),
        ),
      ],
    );
  }
}
