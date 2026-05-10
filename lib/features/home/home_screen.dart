import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import '../history/history_models.dart';
import '../history/session_repository.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';
import 'suggested_knife.dart';

/// Session "% in band" thresholds. Sessions at or above [_inBandGoodPct]
/// render as good (green); at or above [_inBandWarnPct] as warn (amber);
/// below as bad (red). Used by Recent sessions on Home and (later)
/// session lists on Knife detail and History.
const _inBandGoodPct = 85;
const _inBandWarnPct = 70;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final knivesAsync = ref.watch(knivesProvider);
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(SsSpacing.s5_5, 12, SsSpacing.s5_5, 24),
          children: [
            const _DeviceStatusRow(),
            const SizedBox(height: 24),
            _GreetingBlock(now: DateTime.now()),
            const SizedBox(height: 20),
            _HeroContinueCard(knivesAsync: knivesAsync),
            const SizedBox(height: 28),
            _SectionHeader(
              title: 'Your knives',
              trailing: 'See all',
              onTrailing: () => context.go(AppRoutes.knives),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 168,
              child: _KnivesStrip(knivesAsync: knivesAsync),
            ),
            const SizedBox(height: 28),
            const _SectionHeader(title: 'Recent sessions'),
            const SizedBox(height: 12),
            _RecentSessionsCard(sessionsAsync: sessionsAsync),
          ],
        ),
      ),
    );
  }
}

class _DeviceStatusRow extends ConsumerWidget {
  const _DeviceStatusRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final battery = ref.watch(batteryLevelProvider).valueOrNull;

    final dotColor = switch (connection) {
      BleConnectionState.connected => SsColors.signalGood,
      BleConnectionState.connecting || BleConnectionState.disconnecting =>
        SsColors.signalWarn,
      BleConnectionState.disconnected => SsColors.signalBad,
    };
    final label = switch (connection) {
      BleConnectionState.connected => 'Sherpa S1 · Connected',
      BleConnectionState.connecting => 'Sherpa S1 · Connecting…',
      BleConnectionState.disconnecting => 'Sherpa S1 · Disconnecting…',
      BleConnectionState.disconnected => 'Sherpa S1 · Disconnected',
    };
    final batteryText = battery == null ? '—' : '$battery%';

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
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
    );
  }
}

class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final weekday = _weekdayName(now.weekday);
    final partOfDay = _partOfDay(now.hour);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$weekday $partOfDay',
          style: TextStyle(
            fontSize: SsFontSize.kicker,
            fontWeight: FontWeight.w600,
            color: SsColors.inkMuted,
            letterSpacing:
                SsTracking.absoluteFor(SsTracking.kicker, SsFontSize.kicker),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ready when you are.',
          style: TextStyle(
            fontSize: SsFontSize.h1Lg,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
            letterSpacing:
                SsTracking.absoluteFor(SsTracking.tight2, SsFontSize.h1Lg),
          ),
        ),
      ],
    );
  }

  String _weekdayName(int w) => const [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday',
        'Friday', 'Saturday', 'Sunday',
      ][w - 1];

  String _partOfDay(int hour) {
    if (hour < 5) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

class _HeroContinueCard extends StatelessWidget {
  const _HeroContinueCard({required this.knivesAsync});
  final AsyncValue<List<Knife>> knivesAsync;

  @override
  Widget build(BuildContext context) {
    return knivesAsync.when(
      loading: () => const SizedBox(height: 200),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load knives.'),
      data: (knives) {
        final suggested = pickSuggestedKnife(knives);
        if (suggested == null) {
          return const _FirstRunHeroCard();
        }
        return _SuggestedHeroCard(knife: suggested);
      },
    );
  }
}

class _SuggestedHeroCard extends StatelessWidget {
  const _SuggestedHeroCard({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final lastCopy = days == null
        ? 'Never sharpened'
        : days == 0
            ? 'Sharpened today'
            : '$days ${days == 1 ? "day" : "days"} since last pass';
    final headline = (days != null && days >= 14)
        ? 'Touch-up recommended.'
        : 'Pick up where you left off.';

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      decoration: BoxDecoration(
        gradient: SsGradient.steelCard,
        borderRadius: BorderRadius.circular(SsRadius.hero),
        boxShadow: SsShadow.steelCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CONTINUE · ${knife.name.toUpperCase()}',
            style: TextStyle(
              fontSize: SsFontSize.kickerSm,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment70,
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kickerWide, SsFontSize.kickerSm),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                knife.targetAngle.toStringAsFixed(
                    knife.targetAngle.truncateToDouble() == knife.targetAngle ? 0 : 1),
                style: TextStyle(
                  fontSize: SsFontSize.num2xl,
                  fontWeight: FontWeight.w600,
                  color: SsColors.parchment,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                  letterSpacing: SsTracking.absoluteFor(
                      SsTracking.tight3, SsFontSize.num2xl),
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '°',
                  style: TextStyle(
                    fontSize: SsFontSize.h2,
                    color: SsColors.parchment70,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            headline,
            style: const TextStyle(
              fontSize: SsFontSize.bodyLg,
              fontWeight: FontWeight.w500,
              color: SsColors.parchment85,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lastCopy,
            style: const TextStyle(
              fontSize: SsFontSize.bodySm,
              color: SsColors.parchment60,
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sharpening flow — coming soon')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SsColors.parchment,
                foregroundColor: SsColors.ink,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SsRadius.card),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              icon: const Icon(Icons.play_arrow, size: 18),
              label: const Text('Start',
                  style: TextStyle(fontSize: SsFontSize.btn, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstRunHeroCard extends StatelessWidget {
  const _FirstRunHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: SsGradient.steelCard,
        borderRadius: BorderRadius.circular(SsRadius.hero),
        boxShadow: SsShadow.steelCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME',
            style: TextStyle(
              fontSize: SsFontSize.kickerSm,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment70,
              letterSpacing: SsTracking.absoluteFor(
                  SsTracking.kickerWide, SsFontSize.kickerSm),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Add your first knife',
            style: TextStyle(
              fontSize: SsFontSize.h2,
              fontWeight: FontWeight.w600,
              color: SsColors.parchment,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Profiles unlock target angles, history, and the right grit progression.',
            style: TextStyle(fontSize: SsFontSize.bodySm, color: SsColors.parchment70),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => context.push(AppRoutes.addKnife),
            style: ElevatedButton.styleFrom(
              backgroundColor: SsColors.parchment,
              foregroundColor: SsColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SsRadius.card),
              ),
              elevation: 0,
            ),
            child: const Text('Add a knife',
                style: TextStyle(fontSize: SsFontSize.btn, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing, this.onTrailing});
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: SsFontSize.h3,
            fontWeight: FontWeight.w600,
            color: SsColors.ink,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailing,
            behavior: HitTestBehavior.opaque,
            child: Text(
              trailing!,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w500,
                color: SsColors.steelDeep,
              ),
            ),
          ),
      ],
    );
  }
}

class _KnivesStrip extends StatelessWidget {
  const _KnivesStrip({required this.knivesAsync});
  final AsyncValue<List<Knife>> knivesAsync;

  @override
  Widget build(BuildContext context) {
    return knivesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load knives.'),
      data: (knives) {
        if (knives.isEmpty) {
          return const _EmptyCard(message: 'No knives yet. Add one to get started.');
        }
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: knives.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final k = knives[i];
            return _KnifeShortcut(
              knife: k,
              onTap: () => context.go('${AppRoutes.knives}/${k.id}'),
            );
          },
        );
      },
    );
  }
}

class _KnifeShortcut extends StatelessWidget {
  const _KnifeShortcut({required this.knife, required this.onTap});
  final Knife knife;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final daysCopy = days == null ? 'New' : '$days d';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: SsColors.surface,
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 72,
              decoration: BoxDecoration(
                color: knife.tone == KnifeTone.placeholder
                    ? SsColors.bgCanvas
                    : SsColors.surfaceSunk,
                borderRadius: BorderRadius.circular(SsRadius.md2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              knife.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${knife.targetAngle.toStringAsFixed(knife.targetAngle.truncateToDouble() == knife.targetAngle ? 0 : 1)}°',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.steelDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  daysCopy,
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSessionsCard extends StatelessWidget {
  const _RecentSessionsCard({required this.sessionsAsync});
  final AsyncValue<List<Session>> sessionsAsync;

  @override
  Widget build(BuildContext context) {
    return sessionsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const _ErrorBanner(message: 'Couldn\'t load sessions.'),
      data: (sessions) {
        if (sessions.isEmpty) {
          return const _EmptyCard(
            message: 'No sessions yet · Sharpen a knife to start your log.',
          );
        }
        final visible = sessions.take(3).toList();
        return Container(
          decoration: BoxDecoration(
            color: SsColors.surface,
            borderRadius: BorderRadius.circular(SsRadius.card),
            border: Border.all(color: SsColors.hairline),
          ),
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: SsColors.hairline),
                _SessionRow(session: visible[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final inBandPct = (session.inBandFraction * 100).round();
    final pctColor = inBandPct >= _inBandGoodPct
        ? SsColors.signalGood
        : inBandPct >= _inBandWarnPct
            ? SsColors.signalWarn
            : SsColors.signalBad;
    final pctTint = inBandPct >= _inBandGoodPct
        ? SsColors.signalGoodTint
        : inBandPct >= _inBandWarnPct
            ? SsColors.warnTint
            : SsColors.badTint32;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s4_5, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.knifeName,
                  style: const TextStyle(
                    fontSize: SsFontSize.body,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_relative(session.startedAt)} · ${session.strokes} strokes · ${_dur(session.duration)}',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: pctTint,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$inBandPct%',
              style: TextStyle(
                fontSize: SsFontSize.caption,
                fontWeight: FontWeight.w600,
                color: pctColor,
                fontFamily: SsFontFamily.mono,
                fontFeatures: SsFontFamily.monoFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _relative(DateTime when) {
    final diff = DateTime.now().toUtc().difference(when);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }

  String _dur(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SsColors.surface,
        borderRadius: BorderRadius.circular(SsRadius.card),
        border: Border.all(color: SsColors.hairline),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: SsFontSize.bodySm, color: SsColors.inkMuted),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SsColors.badTint32,
        borderRadius: BorderRadius.circular(SsRadius.md2),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: SsFontSize.bodySm,
          color: SsColors.signalBad,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
