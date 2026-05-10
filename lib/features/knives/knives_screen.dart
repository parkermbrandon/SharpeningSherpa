import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../home/suggested_knife.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

enum _KnivesFilter { all, recent, western, japanese, folding }

class KnivesScreen extends ConsumerStatefulWidget {
  const KnivesScreen({super.key});

  @override
  ConsumerState<KnivesScreen> createState() => _KnivesScreenState();
}

class _KnivesScreenState extends ConsumerState<KnivesScreen> {
  _KnivesFilter _filter = _KnivesFilter.all;

  @override
  Widget build(BuildContext context) {
    final knivesAsync = ref.watch(knivesProvider);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: knivesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(SsSpacing.s5_5),
            child: SsErrorBanner(message: 'Couldn\'t load knives.'),
          ),
          data: (allKnives) {
            final filtered = _applyFilter(allKnives);
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      SsSpacing.s5_5, 12, SsSpacing.s5_5, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SsKicker('Collection · ${allKnives.length}'),
                        const SizedBox(height: 6),
                        const Text(
                          'Knives',
                          style: TextStyle(
                            fontSize: SsFontSize.h1Lg,
                            fontWeight: FontWeight.w600,
                            color: SsColors.ink,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _FilterRow(
                          active: _filter,
                          onChange: (f) => setState(() => _filter = f),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (allKnives.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(SsSpacing.s5_5),
                      child: _BigAddKnifeCard(
                        onTap: () => context.push(AppRoutes.addKnife),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: SsSpacing.s5_5),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _KnifeCard(
                          knife: filtered[i],
                          onTap: () => context.go(
                            '${AppRoutes.knives}/${filtered[i].id}',
                          ),
                        ),
                        childCount: filtered.length,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                        SsSpacing.s5_5, 12, SsSpacing.s5_5, 24),
                    sliver: SliverToBoxAdapter(
                      child: _AddKnifeRow(
                        onTap: () => context.push(AppRoutes.addKnife),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<Knife> _applyFilter(List<Knife> all) {
    switch (_filter) {
      case _KnivesFilter.all:
        return all;
      case _KnivesFilter.recent:
        final now = DateTime.now().toUtc();
        return all
            .where((k) =>
                k.lastSharpenedAt != null &&
                now.difference(k.lastSharpenedAt!).inDays <= 30)
            .toList();
      case _KnivesFilter.western:
      case _KnivesFilter.japanese:
      case _KnivesFilter.folding:
        // TODO: requires a Knife.category enum field; out of scope this turn.
        return all;
    }
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.active, required this.onChange});
  final _KnivesFilter active;
  final ValueChanged<_KnivesFilter> onChange;

  @override
  Widget build(BuildContext context) {
    final entries = <(_KnivesFilter, String)>[
      (_KnivesFilter.all, 'All'),
      (_KnivesFilter.recent, 'Recent'),
      (_KnivesFilter.western, 'Western'),
      (_KnivesFilter.japanese, 'Japanese'),
      (_KnivesFilter.folding, 'Folding'),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (id, label) = entries[i];
          return SsFilterChip(
            label: label,
            selected: id == active,
            onTap: () => onChange(id),
          );
        },
      ),
    );
  }
}

class _KnifeCard extends StatelessWidget {
  const _KnifeCard({required this.knife, required this.onTap});
  final Knife knife;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysSinceSharpened(knife);
    final lastCopy = days == null ? 'New' : '${days}d';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: SsColors.surface,
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SsKnifePhoto(
                  height: 110,
                  radius: SsRadius.md2,
                  tone: knife.tone == KnifeTone.placeholder
                      ? SsKnifePhotoTone.muted
                      : SsKnifePhotoTone.regular,
                ),
                if (knife.lastSharpenedAt == null)
                  const Positioned(
                    top: 6,
                    left: 6,
                    child: SsStatusPill(label: 'NEW', tone: SsPillTone.brass),
                  ),
              ],
            ),
            const SizedBox(height: 10),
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
            Text(
              knife.subLabel ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_fmtAngle(knife.targetAngle)}°',
                  style: const TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.steelDeep,
                    fontWeight: FontWeight.w600,
                    fontFamily: SsFontFamily.mono,
                  ),
                ),
                Text(
                  lastCopy,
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

  String _fmtAngle(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _AddKnifeRow extends StatelessWidget {
  const _AddKnifeRow({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(
            color: SsColors.hairline2,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 18, color: SsColors.ink2),
            SizedBox(width: 8),
            Text(
              'Add a knife',
              style: TextStyle(
                fontSize: SsFontSize.btn,
                fontWeight: FontWeight.w600,
                color: SsColors.ink2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigAddKnifeCard extends StatelessWidget {
  const _BigAddKnifeCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline2, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, size: 28, color: SsColors.ink2),
            SizedBox(height: 8),
            Text(
              'Add your first knife',
              style: TextStyle(
                fontSize: SsFontSize.bodyLg,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Profiles, history, and target angles unlock from here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
