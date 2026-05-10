import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../routing/app_router.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_section_header.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../history/history_models.dart';
import '../history/session_quality.dart';
import '../history/session_repository.dart';
import '../home/suggested_knife.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

class KnifeDetailScreen extends ConsumerWidget {
  const KnifeDetailScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final sessionsAsync = ref.watch(sessionsByKnifeProvider(knifeId));

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const SsKicker('Knife'),
        actions: [
          TextButton(
            onPressed: () => context.push(
              '${AppRoutes.addKnife}?editId=$knifeId',
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
      body: knivesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this knife.'),
        ),
        data: (knives) {
          final knife = knives.where((k) => k.id == knifeId).firstOrNull;
          if (knife == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Knife not found.'),
            );
          }
          return _Body(knife: knife, sessionsAsync: sessionsAsync);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.knife, required this.sessionsAsync});
  final Knife knife;
  final AsyncValue<List<Session>> sessionsAsync;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          SsSpacing.s5_5, 8, SsSpacing.s5_5, 96),
      children: [
        SsKnifePhoto(
          height: 200,
          radius: SsRadius.hero,
          tone: knife.tone == KnifeTone.placeholder
              ? SsKnifePhotoTone.muted
              : SsKnifePhotoTone.regular,
        ),
        const SizedBox(height: 16),
        Text(
          knife.name,
          style: const TextStyle(
            fontSize: SsFontSize.h2Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        if (knife.subLabel != null) ...[
          const SizedBox(height: 4),
          Text(
            knife.subLabel!,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
        ],
        const SizedBox(height: 12),
        _TagRow(knife: knife),
        const SizedBox(height: 20),
        _SpecStrip(knife: knife),
        const SizedBox(height: 20),
        sessionsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SsErrorBanner(message: 'Couldn\'t load sessions.'),
          data: (sessions) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sessions.isNotEmpty) ...[
                const SsSectionHeader(title: 'Edge condition'),
                const SizedBox(height: 12),
                _EdgeConditionCard(sessions: sessions),
                const SizedBox(height: 20),
              ],
              SsSectionHeader(
                title: 'Recent sessions',
                trailing: sessions.length > 5 ? 'See all' : null,
                onTrailing: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Filtered history — coming soon')),
                ),
              ),
              const SizedBox(height: 12),
              if (sessions.isEmpty)
                SsCard(
                  padding: const EdgeInsets.all(18),
                  child: const Text(
                    'First session coming up — sharpen this knife to start its log.',
                    style: TextStyle(
                      fontSize: SsFontSize.bodySm,
                      color: SsColors.inkMuted,
                    ),
                  ),
                )
              else
                SsListCard(
                  children: [
                    for (final s in sessions.take(5)) _SessionRow(session: s),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sharpening flow — coming soon')),
            ),
            child: const Text('Sharpen this knife'),
          ),
        ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    // null → never sharpened → treat as 0 days → not overdue.
    final overdue = (daysSinceSharpened(knife) ?? 0) >= 14;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (knife.steel != null)
          SsStatusPill(label: knife.steel!, tone: SsPillTone.steel),
        SsStatusPill(
          label: knife.bevelType == BevelType.double ? 'Double bevel' : 'Single bevel',
          tone: SsPillTone.neutral,
        ),
        if (overdue)
          const SsStatusPill(label: 'Touch-up due', tone: SsPillTone.warn),
      ],
    );
  }
}

class _SpecStrip extends StatelessWidget {
  const _SpecStrip({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final last = knife.lastSharpenedAt;
    final diffDays = last == null
        ? null
        : DateTime.now().toUtc().difference(last).inDays;
    final lastCopy = diffDays == null
        ? '—'
        : diffDays == 0
            ? 'Today'
            : '${diffDays}d ago';
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _SpecCell(
              label: 'TARGET',
              value: '${_fmtAngle(knife.targetAngle)}°',
              mono: true,
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _SpecCell(
              label: 'LIFETIME',
              value: knife.lifetimeStrokes.toString(),
              mono: true,
            ),
            const VerticalDivider(width: 1, color: SsColors.hairline),
            _SpecCell(label: 'LAST', value: lastCopy, mono: false),
          ],
        ),
      ),
    );
  }

  String _fmtAngle(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({required this.label, required this.value, required this.mono});
  final String label;
  final String value;
  final bool mono;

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
            style: TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
              fontFamily: mono ? SsFontFamily.mono : SsFontFamily.ui,
              fontFeatures: mono ? SsFontFamily.monoFeatures : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _EdgeConditionCard extends StatelessWidget {
  const _EdgeConditionCard({required this.sessions});
  final List<Session> sessions;

  @override
  Widget build(BuildContext context) {
    final series = sessions.reversed
        .map((s) => s.inBandFraction.clamp(0.0, 1.0))
        .toList();
    return SsCard(
      padding: const EdgeInsets.fromLTRB(SsSpacing.s4_5, 16, SsSpacing.s4_5, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'In-band % over time',
            style: TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(series: series),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '● ${sessions.length} sharpening ${sessions.length == 1 ? "pass" : "passes"}',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.brass,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.series});
  final List<double> series;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    final stroke = Paint()
      ..color = SsColors.steel
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = SsColors.brass..style = PaintingStyle.fill;

    final path = Path();
    for (var i = 0; i < series.length; i++) {
      final x = series.length == 1
          ? size.width / 2
          : (i / (series.length - 1)) * size.width;
      final y = size.height - (series[i] * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, stroke);
    for (var i = 0; i < series.length; i++) {
      final x = series.length == 1
          ? size.width / 2
          : (i / (series.length - 1)) * size.width;
      final y = size.height - (series[i] * size.height);
      canvas.drawCircle(Offset(x, y), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.series != series;
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final pct = (session.inBandFraction * 100).round();
    final pillTone = pct >= inBandGoodPct
        ? SsPillTone.good
        : pct >= inBandWarnPct
            ? SsPillTone.warn
            : SsPillTone.bad;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _relative(session.startedAt),
                      style: const TextStyle(
                        fontSize: SsFontSize.body,
                        fontWeight: FontWeight.w600,
                        color: SsColors.ink,
                      ),
                    ),
                    if (session.isPersonalBest) ...[
                      const SizedBox(width: 8),
                      const SsStatusPill(label: 'Best', tone: SsPillTone.brass),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.strokes} strokes · ${_dur(session.duration)}',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SsStatusPill(label: '$pct%', tone: pillTone, mono: true),
        ],
      ),
    );
  }

  String _relative(DateTime when) {
    final diff = DateTime.now().toUtc().difference(when);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final weeks = (diff.inDays / 7).floor();
    return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
  }

  String _dur(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}
