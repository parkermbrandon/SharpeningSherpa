import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'knives_models.dart';

/// Read/write contract for the user's knife collection.
///
/// All concrete persistence (drift in turn 2) goes behind this. Repository
/// methods are async-first to keep the interface stable across in-memory
/// and SQLite backings.
abstract class KnifeRepository {
  /// Snapshot of every knife in stable display order (most-recently
  /// sharpened first, falling back to creation time).
  Future<List<Knife>> getAll();

  Future<Knife?> getById(String id);

  /// Insert a new knife or replace an existing one with the same id.
  Future<void> save(Knife knife);

  Future<void> delete(String id);

  /// Live updates of the collection. The implementation is free to emit
  /// the full list on every change (stub does this) or diff later.
  Stream<List<Knife>> watchAll();
}

/// In-memory implementation used through turn 1.
/// Drift-backed implementation lands in turn 2 — see
/// `lib/persistence/app_database.dart`.
class InMemoryKnifeRepository implements KnifeRepository {
  InMemoryKnifeRepository({Iterable<Knife> seed = const []})
      : _items = {for (final k in seed) k.id: k} {
    _last = _snapshot();
  }

  final Map<String, Knife> _items;
  final _controller = StreamController<List<Knife>>.broadcast();
  List<Knife> _last = const [];

  @override
  Future<List<Knife>> getAll() async => _snapshot();

  @override
  Future<Knife?> getById(String id) async => _items[id];

  @override
  Future<void> save(Knife knife) async {
    _items[knife.id] = knife;
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    if (_items.remove(id) != null) _emit();
  }

  @override
  Stream<List<Knife>> watchAll() async* {
    yield _last;
    yield* _controller.stream;
  }

  List<Knife> _snapshot() {
    final list = _items.values.toList();
    list.sort((a, b) {
      final aTs = (a.lastSharpenedAt ?? a.createdAt).millisecondsSinceEpoch;
      final bTs = (b.lastSharpenedAt ?? b.createdAt).millisecondsSinceEpoch;
      return bTs.compareTo(aTs);
    });
    return list;
  }

  void _emit() {
    _last = _snapshot();
    _controller.add(_last);
  }
}

/// Active [KnifeRepository]. Defaults to an empty in-memory store; tests
/// override via `ProviderScope(overrides: [...])`. Turn 2 replaces the
/// default with a drift-backed implementation.
final knifeRepositoryProvider = Provider<KnifeRepository>((ref) {
  return InMemoryKnifeRepository();
});

/// Live snapshot of the collection.
final knivesProvider = StreamProvider<List<Knife>>((ref) {
  return ref.watch(knifeRepositoryProvider).watchAll();
});
