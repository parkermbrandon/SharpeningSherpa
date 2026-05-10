import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_heatmap.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import 'history_models.dart';
import 'session_format.dart';
import 'session_grouping.dart';
import 'session_quality.dart';
import 'session_repository.dart';

enum _Filter { all, thisMonth, personalBests, western }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _Filter _active = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: sessionsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(SsSpacing.s5_5),
            child: SsErrorBanner(message: 'Couldn\'t load sessions.'),
          ),
          data: (sessions) {
            final now = DateTime.now().toUtc();
            final filtered = _applyFilter(sessions, _active, now);
            final buckets = groupSessionsByPeriod(filtered, now: now);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                  SsSpacing.s5_5, 12, SsSpacing.s5_5, 32),
              children: [
                _Header(sessions: sessions, now: now),
                const SizedBox(height: 18),
                if (sessions.isEmpty)
                  const _EmptyEverCard()
                else ...[
                  _HeatmapCard(sessions: sessions, now: now),
                  const SizedBox(height: 18),
                  _FilterChipRow(
                    active: _active,
                    onChange: (f) => setState(() => _active = f),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const _EmptyFilterCard()
                  else
                    for (final b in buckets) ...[
                      const SizedBox(height: 6),
                      SsKicker(b.heading.toUpperCase()),
                      const SizedBox(height: 8),
                      SsListCard(
                        children: [
                          for (final s in b.sessions) _SessionRow(session: s),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

List<Session> _applyFilter(List<Session> all, _Filter f, DateTime now) {
  return switch (f) {
    _Filter.all => all,
    _Filter.thisMonth => all
        .where((s) =>
            s.startedAt.year == now.year && s.startedAt.month == now.month)
        .toList(),
    _Filter.personalBests => all.where((s) => s.isPersonalBest).toList(),
    // TODO: requires Knife.category enum field — same situation as the
    // Knives list. Currently a no-op filter.
    _Filter.western => all,
  };
}

class _Header extends StatelessWidget {
  const _Header({required this.sessions, required this.now});
  final List<Session> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final earliest = sessions.isEmpty
        ? null
        : sessions
            .map((s) => s.startedAt)
            .reduce((a, b) => a.isBefore(b) ? a : b);
    final span = earliest == null
        ? 0
        : now.difference(earliest).inDays.clamp(0, 84);
    final kicker = sessions.isEmpty
        ? 'No sessions yet'
        : '$span ${span == 1 ? "day" : "days"} · '
            '${sessions.length} ${sessions.length == 1 ? "session" : "sessions"}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SsKicker(kicker),
        const SizedBox(height: 6),
        const Text(
          'History',
          style: TextStyle(
            fontSize: SsFontSize.h1Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
      ],
    );
  }
}

const _legendColors = [
  SsColors.hairline,
  SsColors.signalGoodTint,
  SsColors.goodTint40,
  SsColors.signalGood,
];

class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({required this.sessions, required this.now});
  final List<Session> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final intensities = _intensitiesFromSessions(sessions, now);
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SsKicker('Practice rhythm'),
              const Spacer(),
              const Text(
                'less',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
              const SizedBox(width: 6),
              for (var i = 0; i < _legendColors.length; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _legendColors[i],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              const Text(
                'more',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SsHeatmap(intensities: intensities),
        ],
      ),
    );
  }
}

/// Build 84 chronological intensity cells (oldest → today).
List<int> _intensitiesFromSessions(List<Session> sessions, DateTime now) {
  const window = 84;
  final today = DateTime.utc(now.year, now.month, now.day);
  final earliest = today.subtract(const Duration(days: window - 1));
  final counts = <int, int>{};
  for (final s in sessions) {
    final day = DateTime.utc(
        s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (day.isBefore(earliest) || day.isAfter(today)) continue;
    final key = day.difference(earliest).inDays;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return List<int>.generate(window, (i) {
    final n = counts[i] ?? 0;
    if (n == 0) return 0;
    if (n == 1) return 1;
    if (n == 2) return 2;
    return 3;
  });
}

class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({required this.active, required this.onChange});
  final _Filter active;
  final ValueChanged<_Filter> onChange;

  @override
  Widget build(BuildContext context) {
    final entries = <(_Filter, String)>[
      (_Filter.all, 'All knives'),
      (_Filter.thisMonth, 'This month'),
      (_Filter.personalBests, 'Personal bests'),
      (_Filter.western, 'Western'),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (f, label) = entries[i];
          return SsFilterChip(
            label: label,
            selected: active == f,
            onTap: () => onChange(f),
          );
        },
      ),
    );
  }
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/sessions/${session.id}'),
      child: Padding(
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
                      Flexible(
                        child: Text(
                          session.knifeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: SsFontSize.body,
                            fontWeight: FontWeight.w600,
                            color: SsColors.ink,
                          ),
                        ),
                      ),
                      if (session.isPersonalBest) ...[
                        const SizedBox(width: 8),
                        const SsStatusPill(
                            label: 'Best', tone: SsPillTone.brass),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${relative(session.startedAt)} · ${session.strokes} strokes · ${formatDur(session.duration)}',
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
      ),
    );
  }
}

class _EmptyEverCard extends StatelessWidget {
  const _EmptyEverCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your first session is waiting',
            style: TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w600,
              color: SsColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick a knife and walk through the flow — your sharpening log lives here.',
            style: TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.knives),
            child: const Text('Browse knives'),
          ),
        ],
      ),
    );
  }
}

class _EmptyFilterCard extends StatelessWidget {
  const _EmptyFilterCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(18),
      child: const Text(
        'Nothing matches that filter.',
        style: TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.inkMuted,
        ),
      ),
    );
  }
}
