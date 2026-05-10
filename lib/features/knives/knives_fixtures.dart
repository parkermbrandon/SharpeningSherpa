import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../history/history_models.dart';
import '../history/session_repository.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

/// Anchor "now" used to compute realistic relative dates. We freeze it to
/// the moment seeding runs so a single fixtures invocation produces a
/// self-consistent set of timestamps.
DateTime _now() => DateTime.now().toUtc();

/// Default tolerance band, in degrees, used by every fixture session.
const _defaultToleranceDeg = 1.0;

/// Synthesize a ~100-sample bevel-angle series around [target] degrees.
/// Noise stddev ~ tolerance * 0.3, with a modest low-frequency wander so
/// the sparkline isn't flat. Deterministic per [seed] so rebuilds don't
/// reshuffle the visualization.
List<double> _synthBevelSeries({
  required double target,
  required double tolerance,
  required int seed,
  int samples = 100,
}) {
  final rng = Random(seed);
  final wanderAmp = tolerance * 0.4;
  final noiseScale = tolerance * 0.6;
  final wanderPeriod = samples / 2.5; // 2.5 sine cycles across the session
  return List<double>.generate(samples, (i) {
    final wander = wanderAmp * sin((i / wanderPeriod) * 2 * pi);
    // Box-Muller-ish — average of three uniforms approximates normal.
    final n = (rng.nextDouble() + rng.nextDouble() + rng.nextDouble() - 1.5)
        * noiseScale;
    return target + wander + n;
  });
}

/// Hand-authored knife profiles. Realistic brands, varied bevel geometry,
/// and one knife with no sessions yet (acts as a "new" affordance source).
List<Knife> buildKnifeFixtures() {
  final now = _now();
  return [
    Knife(
      id: 'k-tojiro-petty',
      name: 'Tojiro Petty',
      subLabel: 'Petty 6" · VG-10',
      type: 'petty',
      lengthInches: 6.0,
      steel: 'VG-10',
      targetAngle: 15.0,
      bevelType: BevelType.double,
      notes: 'Honyaki — watch the kissaki near the tip.',
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 4)),
      lifetimeStrokes: 1240,
      createdAt: now.subtract(const Duration(days: 220)),
    ),
    Knife(
      id: 'k-shun-classic',
      name: 'Shun Classic Chef',
      subLabel: 'Chef 8" · VG-MAX',
      type: 'chef',
      lengthInches: 8.0,
      steel: 'VG-MAX',
      targetAngle: 16.0,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 18)),
      lifetimeStrokes: 3420,
      createdAt: now.subtract(const Duration(days: 410)),
    ),
    Knife(
      id: 'k-wusthof-classic',
      name: 'Wüsthof Classic',
      subLabel: 'Chef 8" · X50CrMoV15',
      type: 'chef',
      lengthInches: 8.0,
      steel: 'X50CrMoV15',
      targetAngle: 20.0,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 32)),
      lifetimeStrokes: 5810,
      createdAt: now.subtract(const Duration(days: 700)),
    ),
    Knife(
      id: 'k-takeda-nakiri',
      name: 'Takeda Nakiri',
      subLabel: 'Nakiri 6.5" · Aogami Super',
      type: 'nakiri',
      lengthInches: 6.5,
      steel: 'Aogami Super',
      targetAngle: 12.0,
      bevelType: BevelType.single,
      notes: 'Single bevel — sharpen the right face only.',
      photoPath: null,
      tone: KnifeTone.regular,
      lastSharpenedAt: now.subtract(const Duration(days: 8)),
      lifetimeStrokes: 980,
      createdAt: now.subtract(const Duration(days: 95)),
    ),
    Knife(
      id: 'k-spyderco-paramilitary',
      name: 'Spyderco Paramilitary 2',
      subLabel: 'Folder 3.4" · CPM-S30V',
      type: 'folder',
      lengthInches: 3.4,
      steel: 'CPM-S30V',
      targetAngle: 17.5,
      bevelType: BevelType.double,
      notes: null,
      photoPath: null,
      tone: KnifeTone.placeholder,
      lastSharpenedAt: null, // never sharpened
      lifetimeStrokes: 0,
      createdAt: now.subtract(const Duration(days: 12)),
    ),
  ];
}

/// Hand-authored session log spread across the last 60 days. Sessions
/// reference knives by id from [buildKnifeFixtures].
List<Session> buildSessionFixtures() {
  final now = _now();

  GritBreakdown gb(String label, int strokes, double inBand) =>
      GritBreakdown(label: label, strokes: strokes, inBandFraction: inBand);

  return [
    _session(
      now: now,
      id: 's-001',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 4,
      duration: const Duration(minutes: 11, seconds: 42),
      strokes: 124,
      inBand: 0.92,
      avgDev: 0.42,
      maxDev: 1.85,
      target: 15.0,
      isBest: true,
      bevelSeries: _synthBevelSeries(
        target: 15.0, tolerance: _defaultToleranceDeg, seed: 1),
      gritBreakdown: [
        gb('#1000', 60, 0.94),
        gb('#3000', 40, 0.91),
        gb('#8000', 24, 0.88),
      ],
    ),
    _session(
      now: now,
      id: 's-002',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 8,
      duration: const Duration(minutes: 14, seconds: 3),
      strokes: 156,
      inBand: 0.87,
      avgDev: 0.55,
      maxDev: 2.10,
      target: 12.0,
      bevelSeries: _synthBevelSeries(
        target: 12.0, tolerance: _defaultToleranceDeg, seed: 2),
      gritBreakdown: [
        gb('#400', 50, 0.79),
        gb('#1000', 70, 0.91),
        gb('#3000', 36, 0.88),
      ],
    ),
    _session(
      now: now,
      id: 's-003',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 18,
      duration: const Duration(minutes: 16, seconds: 30),
      strokes: 198,
      inBand: 0.78,
      avgDev: 0.81,
      maxDev: 2.94,
      target: 16.0,
      bevelSeries: _synthBevelSeries(
        target: 16.0, tolerance: _defaultToleranceDeg, seed: 3),
      gritBreakdown: [
        gb('#1000', 90, 0.81),
        gb('#3000', 68, 0.78),
        gb('#8000', 40, 0.71),
      ],
    ),
    _session(
      now: now,
      id: 's-004',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 22,
      duration: const Duration(minutes: 9, seconds: 15),
      strokes: 102,
      inBand: 0.81,
      avgDev: 0.69,
      maxDev: 2.40,
      target: 15.0,
      bevelSeries: _synthBevelSeries(
        target: 15.0, tolerance: _defaultToleranceDeg, seed: 4),
    ),
    _session(
      now: now,
      id: 's-005',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 32,
      duration: const Duration(minutes: 19, seconds: 48),
      strokes: 240,
      inBand: 0.72,
      avgDev: 1.10,
      maxDev: 3.40,
      target: 20.0,
      bevelSeries: _synthBevelSeries(
        target: 20.0, tolerance: _defaultToleranceDeg, seed: 5),
    ),
    _session(
      now: now,
      id: 's-006',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 38,
      duration: const Duration(minutes: 13, seconds: 21),
      strokes: 168,
      inBand: 0.83,
      avgDev: 0.66,
      maxDev: 2.18,
      target: 16.0,
    ),
    _session(
      now: now,
      id: 's-007',
      knifeId: 'k-takeda-nakiri',
      knifeName: 'Takeda Nakiri',
      daysAgo: 41,
      duration: const Duration(minutes: 12, seconds: 5),
      strokes: 138,
      inBand: 0.89,
      avgDev: 0.50,
      maxDev: 1.95,
      target: 12.0,
    ),
    _session(
      now: now,
      id: 's-008',
      knifeId: 'k-tojiro-petty',
      knifeName: 'Tojiro Petty',
      daysAgo: 47,
      duration: const Duration(minutes: 10, seconds: 30),
      strokes: 116,
      inBand: 0.85,
      avgDev: 0.58,
      maxDev: 2.05,
      target: 15.0,
    ),
    _session(
      now: now,
      id: 's-009',
      knifeId: 'k-wusthof-classic',
      knifeName: 'Wüsthof Classic',
      daysAgo: 53,
      duration: const Duration(minutes: 18, seconds: 12),
      strokes: 222,
      inBand: 0.69,
      avgDev: 1.22,
      maxDev: 3.65,
      target: 20.0,
    ),
    _session(
      now: now,
      id: 's-010',
      knifeId: 'k-shun-classic',
      knifeName: 'Shun Classic Chef',
      daysAgo: 58,
      duration: const Duration(minutes: 15, seconds: 0),
      strokes: 184,
      inBand: 0.80,
      avgDev: 0.73,
      maxDev: 2.40,
      target: 16.0,
    ),
  ];
}

Session _session({
  required DateTime now,
  required String id,
  required String knifeId,
  required String knifeName,
  required int daysAgo,
  required Duration duration,
  required int strokes,
  required double inBand,
  required double avgDev,
  required double maxDev,
  required double target,
  bool isBest = false,
  List<double> bevelSeries = const [],
  List<GritBreakdown>? gritBreakdown,
}) {
  return Session(
    id: id,
    knifeId: knifeId,
    knifeName: knifeName,
    startedAt: now.subtract(Duration(days: daysAgo)),
    duration: duration,
    strokes: strokes,
    inBandFraction: inBand,
    avgDeviationDeg: avgDev,
    maxDeviationDeg: maxDev,
    isPersonalBest: isBest,
    targetAngleDeg: target,
    toleranceDeg: _defaultToleranceDeg,
    bevelSeries: bevelSeries,
    gritBreakdown: gritBreakdown,
    note: null,
  );
}

/// Build seeded in-memory repositories ready to drop into ProviderScope
/// overrides. Returns a record `({KnifeRepository knives, SessionRepository sessions})`.
({KnifeRepository knives, SessionRepository sessions}) _buildSeededRepositories() {
  return (
    knives: InMemoryKnifeRepository(seed: buildKnifeFixtures()),
    sessions: InMemorySessionRepository(seed: buildSessionFixtures()),
  );
}

/// ProviderScope override list for the seeded repos. Use from `main.dart`.
List<Override> seededRepositoryOverrides() {
  final repos = _buildSeededRepositories();
  return [
    knifeRepositoryProvider.overrideWithValue(repos.knives),
    sessionRepositoryProvider.overrideWithValue(repos.sessions),
  ];
}
