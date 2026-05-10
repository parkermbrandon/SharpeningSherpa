import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_check_row.dart';
import '../../design_system/components/ss_error_banner.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_knife_photo.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/components/ss_stepper.dart';
import '../../design_system/tokens.dart';
import '../home/suggested_knife.dart';
import '../knives/knife_repository.dart';
import '../knives/knives_models.dart';
import 'grits.dart';

const _angleMin = 8.0;
const _angleMax = 30.0;
const _angleStep = 0.5;
const _angleTicks = <double>[10, 15, 20, 25, 30];
const _minutesPerGrit = 4;

class PreSessionScreen extends ConsumerStatefulWidget {
  const PreSessionScreen({super.key, required this.knifeId});

  final String knifeId;

  @override
  ConsumerState<PreSessionScreen> createState() => _PreSessionScreenState();
}

class _PreSessionScreenState extends ConsumerState<PreSessionScreen> {
  double? _angle;
  Set<String> _selectedGritIds = kGrits.map((g) => g.id).toSet();

  @override
  Widget build(BuildContext context) {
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
        title: const SsKicker('New session'),
      ),
      body: knivesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Padding(
          padding: EdgeInsets.all(SsSpacing.s5_5),
          child: SsErrorBanner(message: 'Couldn\'t load this knife.'),
        ),
        data: (knives) {
          final knife = knives.where((k) => k.id == widget.knifeId).firstOrNull;
          if (knife == null) {
            return const Padding(
              padding: EdgeInsets.all(SsSpacing.s5_5),
              child: SsErrorBanner(message: 'Knife not found.'),
            );
          }
          final angle = _angle ?? knife.targetAngle;
          return _Body(
            knife: knife,
            angle: angle,
            selectedGritIds: _selectedGritIds,
            onAngle: (v) => setState(() => _angle = v),
            onToggleGrit: (id) => setState(() {
              if (_selectedGritIds.contains(id)) {
                _selectedGritIds = {..._selectedGritIds}..remove(id);
              } else {
                _selectedGritIds = {..._selectedGritIds, id};
              }
            }),
            onBegin: () => context.push(
              '/sharpening/${widget.knifeId}/calibration',
            ),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.knife,
    required this.angle,
    required this.selectedGritIds,
    required this.onAngle,
    required this.onToggleGrit,
    required this.onBegin,
  });

  final Knife knife;
  final double angle;
  final Set<String> selectedGritIds;
  final ValueChanged<double> onAngle;
  final ValueChanged<String> onToggleGrit;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final canBegin = selectedGritIds.isNotEmpty;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 8, SsSpacing.s5_5, 120),
          children: [
            _KnifeCard(knife: knife),
            const SizedBox(height: 22),
            _AngleSection(knife: knife, angle: angle, onAngle: onAngle),
            const SizedBox(height: 22),
            _GritsSection(
              selectedIds: selectedGritIds,
              onToggle: onToggleGrit,
            ),
          ],
        ),
        Positioned(
          left: SsSpacing.s5_5,
          right: SsSpacing.s5_5,
          bottom: 16,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canBegin ? onBegin : null,
              child: const Text('Begin calibration'),
            ),
          ),
        ),
      ],
    );
  }
}

class _KnifeCard extends StatelessWidget {
  const _KnifeCard({required this.knife});
  final Knife knife;

  @override
  Widget build(BuildContext context) {
    final overdue = (daysSinceSharpened(knife) ?? 0) >= 14;
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: SsKnifePhoto(
              height: 80,
              radius: SsRadius.md2,
              tone: knife.tone == KnifeTone.placeholder
                  ? SsKnifePhotoTone.muted
                  : SsKnifePhotoTone.regular,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  knife.name,
                  style: const TextStyle(
                    fontSize: SsFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                if (knife.subLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    knife.subLabel!,
                    style: const TextStyle(
                      fontSize: SsFontSize.caption,
                      color: SsColors.inkMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (overdue)
                      const SsStatusPill(
                          label: 'Touch-up', tone: SsPillTone.warn),
                    SsStatusPill(
                      label: '${knife.lifetimeStrokes} strokes',
                      tone: SsPillTone.neutral,
                      mono: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AngleSection extends StatelessWidget {
  const _AngleSection({
    required this.knife,
    required this.angle,
    required this.onAngle,
  });

  final Knife knife;
  final double angle;
  final ValueChanged<double> onAngle;

  @override
  Widget build(BuildContext context) {
    final hint = knife.type == null
        ? 'Recommended for this knife · ${_fmt(knife.targetAngle)}°'
        : 'Recommended for ${knife.type} · ${_fmt(knife.targetAngle)}°';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SsKicker('Target angle'),
        const SizedBox(height: 4),
        Text(
          hint,
          style: const TextStyle(
            fontSize: SsFontSize.caption,
            color: SsColors.inkMuted,
          ),
        ),
        const SizedBox(height: 12),
        SsStepper(
          value: angle,
          min: _angleMin,
          max: _angleMax,
          step: _angleStep,
          onChanged: onAngle,
          format: (v) => '${_fmt(v)}°',
        ),
        const SizedBox(height: 10),
        _TickRow(angle: angle, onTick: onAngle),
      ],
    );
  }

  static String _fmt(double a) =>
      a.truncateToDouble() == a ? a.toStringAsFixed(0) : a.toStringAsFixed(1);
}

class _TickRow extends StatelessWidget {
  const _TickRow({required this.angle, required this.onTick});
  final double angle;
  final ValueChanged<double> onTick;

  @override
  Widget build(BuildContext context) {
    final closest = _closest(angle);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final t in _angleTicks)
          GestureDetector(
            onTap: () => onTick(t),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                '${t.toStringAsFixed(0)}°',
                style: TextStyle(
                  fontSize: SsFontSize.bodySm,
                  fontWeight: t == closest ? FontWeight.w700 : FontWeight.w500,
                  color: t == closest ? SsColors.ink : SsColors.inkMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }

  double _closest(double a) {
    double best = _angleTicks.first;
    double bestDiff = (a - best).abs();
    for (final t in _angleTicks) {
      final d = (a - t).abs();
      if (d < bestDiff) {
        best = t;
        bestDiff = d;
      }
    }
    return best;
  }
}

class _GritsSection extends StatelessWidget {
  const _GritsSection({required this.selectedIds, required this.onToggle});
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final count = selectedIds.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SsKicker('Grit progression'),
        const SizedBox(height: 8),
        SsListCard(
          children: [
            for (final g in kGrits)
              SsCheckRow(
                label: g.label,
                sub: g.sub,
                checked: selectedIds.contains(g.id),
                onChanged: (_) => onToggle(g.id),
                trailing: _PositionBar(position: g.position),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '$count ${count == 1 ? "stage" : "stages"} selected · '
            'Est. ${count * _minutesPerGrit} min',
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _PositionBar extends StatelessWidget {
  const _PositionBar({required this.position});
  final double position;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 6,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: SsColors.hairline,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: position,
            child: Container(
              decoration: BoxDecoration(
                color: SsColors.steelDeep,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
