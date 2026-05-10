import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_sparkline.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../history/history_models.dart';
import '../history/session_format.dart';
import '../history/session_repository.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';

/// Read-only Summary screen. The post-session "just completed" mode
/// (with cleared back stack and "Done → Home") ships with the dedicated
/// Sharpen turn; today this only renders existing fixture sessions
/// reached from Home / Knife detail / History session-row taps.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsProvider);
    final knivesAsync = ref.watch(knivesProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('Session complete'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share — coming soon')),
            ),
          ),
        ],
      ),
      body: sessionsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this session.'),
        ),
        data: (sessions) {
          final session =
              sessions.where((s) => s.id == sessionId).firstOrNull;
          if (session == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Session not found.'),
            );
          }
          final knife = knivesAsync.valueOrNull
              ?.where((k) => k.id == session.knifeId)
              .firstOrNull;
          return _Body(session: session, knife: knife);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.session, required this.knife});
  final Session session;
  final Knife? knife;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 8, SsSpacing.s5_5, 120),
          children: [
            _KnifeHeader(session: session, knife: knife),
            const SizedBox(height: 18),
            _HeroScoreCard(session: session),
            const SizedBox(height: 18),
            _StatsGrid(session: session),
            if (session.gritBreakdown != null) ...[
              const SizedBox(height: 18),
              const SsKicker('By grit'),
              const SizedBox(height: 8),
              _ByGritCard(breakdowns: session.gritBreakdown!),
            ],
          ],
        ),
        Positioned(
          left: SsSpacing.s5_5,
          right: SsSpacing.s5_5,
          bottom: 16,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add note — coming soon')),
                  ),
                  child: const Text('Add note'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KnifeHeader extends StatelessWidget {
  const _KnifeHeader({required this.session, required this.knife});
  final Session session;
  final Knife? knife;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _timeOfDay(session.startedAt);
    final dateLabel = relative(session.startedAt);
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: SsKnifePhoto(
            height: 56,
            radius: SsRadius.md2,
            tone: knife?.tone == KnifeTone.placeholder
                ? SsKnifePhotoTone.muted
                : SsKnifePhotoTone.regular,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.knifeName,
                style: const TextStyle(
                  fontSize: SsFontSize.bodyLg,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$dateLabel · $timeLabel · ${formatDur(session.duration)}',
                style: const TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// "7:42 AM" formatting without intl. The fixture sessions are UTC
  /// timestamps; render the time-of-day component directly.
  String _timeOfDay(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$mm $ampm';
  }
}

class _HeroScoreCard extends StatelessWidget {
  const _HeroScoreCard({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final pct = (session.inBandFraction * 100).round();
    final supportive = _supportiveLine(session);
    final hasSeries = session.bevelSeries.isNotEmpty;
    final low = session.targetAngleDeg - session.toleranceDeg;
    final high = session.targetAngleDeg + session.toleranceDeg;
    // Pad the y viewport by 2.5× tolerance on each side so the band
    // doesn't crowd the top/bottom edges (1× for the band itself, 1.5×
    // headroom above and below).
    final yMin = session.targetAngleDeg - session.toleranceDeg * 2.5;
    final yMax = session.targetAngleDeg + session.toleranceDeg * 2.5;

    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      radius: SsRadius.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SsKicker('In band'),
              const Spacer(),
              if (session.isPersonalBest)
                const SsStatusPill(label: 'Personal best', tone: SsPillTone.brass),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct',
                style: TextStyle(
                  fontSize: SsFontSize.numLg,
                  fontWeight: FontWeight.w600,
                  color: SsColors.ink,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight2, SsFontSize.numLg),
                  height: 1.0,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Text(
                  '%',
                  style: TextStyle(
                    fontSize: SsFontSize.h2,
                    color: SsColors.inkMuted,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            supportive,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.ink2,
            ),
          ),
          const SizedBox(height: 14),
          if (hasSeries)
            SsSparkline(
              series: session.bevelSeries,
              bandLow: low,
              bandHigh: high,
              yMin: yMin,
              yMax: yMax,
              lineColor: SsColors.steelDeep,
              // Sparkline-of-many doesn't need brass dots at every sample.
              dotIndices: const [],
            )
          else
            Container(
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SsColors.surfaceSunk,
                borderRadius: BorderRadius.circular(SsRadius.md2),
              ),
              child: const SsKicker('No live data captured'),
            ),
        ],
      ),
    );
  }

  String _supportiveLine(Session s) {
    if (s.inBandFraction >= 0.85 && s.isPersonalBest) {
      return 'Your steadiest pass on this blade.';
    }
    if (s.inBandFraction >= 0.85) {
      return 'Tight, calm work — that\'s a clean edge.';
    }
    if (s.inBandFraction >= 0.70) {
      return 'Solid pass. The needle stayed honest.';
    }
    return 'A little wobbly today — try slower strokes next time.';
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(
              label: 'STROKES',
              value: session.strokes.toString(),
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(
              label: 'AVG DEV',
              value: '${session.avgDeviationDeg.toStringAsFixed(2)}°',
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _StatCell(
              label: 'MAX DEV',
              value: '${session.maxDeviationDeg.toStringAsFixed(2)}°',
            ),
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

class _ByGritCard extends StatelessWidget {
  const _ByGritCard({required this.breakdowns});
  final List<GritBreakdown> breakdowns;

  @override
  Widget build(BuildContext context) {
    return SsListCard(
      children: [
        for (final b in breakdowns) _ByGritRow(breakdown: b),
      ],
    );
  }
}

class _ByGritRow extends StatelessWidget {
  const _ByGritRow({required this.breakdown});
  final GritBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final pct = (breakdown.inBandFraction * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              breakdown.label,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
                fontFamily: SsFontFamily.mono,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: breakdown.inBandFraction,
                minHeight: 6,
                color: SsColors.steelDeep,
                backgroundColor: SsColors.hairline,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${breakdown.strokes}',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
              fontFamily: SsFontFamily.mono,
            ),
          ),
          const SizedBox(width: 8),
          SsStatusPill(label: '$pct%', tone: SsPillTone.neutral, mono: true),
        ],
      ),
    );
  }
}
