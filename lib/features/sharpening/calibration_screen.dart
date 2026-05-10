import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import 'calibration_painter.dart';

/// Whether calibration was launched from inside a session or as a
/// standalone flow from Settings → Recalibrate device. The flow guidance
/// in `design/flow.md` § Journey 5 makes this distinction load-bearing
/// for the post-stable transition.
enum CalibrationMode { session, standalone }

const _wanderSeconds = 3.0;
// _steadySeconds is referenced only via _totalSeconds; named here so the
// 6s timeline reads as 3+3 rather than a magic 6.
const _steadySeconds = 3.0;
const _totalSeconds = _wanderSeconds + _steadySeconds;
const _frameRate = 30; // Hz — Timer.periodic at ~33ms.

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({
    super.key,
    required this.mode,
    this.knifeId,
  });

  final CalibrationMode mode;
  final String? knifeId;

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  Timer? _ticker;
  double _elapsed = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 1000 ~/ _frameRate),
      _tick,
    );
  }

  void _tick(Timer t) {
    if (!mounted) return;
    setState(() => _elapsed += 1 / _frameRate);
    if (_elapsed >= _totalSeconds && !_completed) {
      _completed = true;
      _ticker?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.mode == CalibrationMode.session && widget.knifeId != null) {
          context.pushReplacement(
              '/sharpening/${widget.knifeId}/sharpen');
        } else {
          context.pop();
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steady = _elapsed >= _wanderSeconds;
    final dot = _dotForElapsed(_elapsed);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('● Calibrate'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Lay the blade flat',
              style: TextStyle(
                fontSize: SsFontSize.h2,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Hold the knife flat against the stone with the clip facing up. '
              'We\'ll lock the baseline as soon as it settles.',
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size.infinite,
                        painter: CalibrationPainter(
                          dot: dot,
                          steady: steady,
                        ),
                      ),
                      if (steady) _Countdown(elapsed: _elapsed),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _StatusCard(steady: steady),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Watch the 30-second guide',
                style: TextStyle(
                  fontSize: SsFontSize.bodySm,
                  color: SsColors.steelDeep,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Wandering dot in the outer band for the first 3s, snapping to a tight
  /// jitter near center for the next 3s.
  Offset _dotForElapsed(double t) {
    if (t < _wanderSeconds) {
      final phase = t * 1.4;
      final r = 0.85 + 0.10 * math.sin(t * 0.9);
      return Offset(r * math.cos(phase * 2 * math.pi),
          r * math.sin(phase * 2 * math.pi * 0.6));
    }
    // Steady: small jitter around center.
    final tt = t - _wanderSeconds;
    final jitter = 0.08;
    return Offset(jitter * math.sin(tt * 6), jitter * math.cos(tt * 7));
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.elapsed});
  final double elapsed;

  @override
  Widget build(BuildContext context) {
    final remaining = (_totalSeconds - elapsed).ceil().clamp(0, 3);
    return Text(
      '$remaining',
      style: const TextStyle(
        fontSize: SsFontSize.displayLg,
        fontWeight: FontWeight.w600,
        color: SsColors.signalGood,
        fontFamily: SsFontFamily.mono,
        height: 1.0,
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.steady});
  final bool steady;

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: steady ? SsColors.signalGood : SsColors.ink55,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              steady ? 'Steady — locking baseline' : 'Looking for level',
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
