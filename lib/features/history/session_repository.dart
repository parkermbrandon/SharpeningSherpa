import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_models.dart';

/// Read/write contract for completed sharpening sessions.
///
/// Sessions are append-only in this turn — drift-backed implementation
/// in turn 2 may add a soft-delete flag.
abstract class SessionRepository {
  /// Every session, newest first.
  Future<List<Session>> getAll();

  /// Sessions for a single knife, newest first.
  Future<List<Session>> getByKnife(String knifeId);

  /// Insert or replace.
  Future<void> save(Session session);

  /// Live updates of the full session list.
  Stream<List<Session>> watchAll();
}

class InMemorySessionRepository implements SessionRepository {
  InMemorySessionRepository({Iterable<Session> seed = const []})
      : _items = {for (final s in seed) s.id: s} {
    _emit();
  }

  final Map<String, Session> _items;
  final _controller = StreamController<List<Session>>.broadcast();
  List<Session> _last = const [];

  @override
  Future<List<Session>> getAll() async => _snapshot();

  @override
  Future<List<Session>> getByKnife(String knifeId) async {
    return _snapshot().where((s) => s.knifeId == knifeId).toList();
  }

  @override
  Future<void> save(Session session) async {
    _items[session.id] = session;
    _emit();
  }

  @override
  Stream<List<Session>> watchAll() async* {
    yield _last;
    yield* _controller.stream;
  }

  List<Session> _snapshot() {
    final list = _items.values.toList();
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  void _emit() {
    _last = _snapshot();
    _controller.add(_last);
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return InMemorySessionRepository();
});

/// Live list of every session.
final sessionsProvider = StreamProvider<List<Session>>((ref) {
  return ref.watch(sessionRepositoryProvider).watchAll();
});

/// Live list of sessions for a given knife.
final sessionsByKnifeProvider =
    StreamProvider.family<List<Session>, String>((ref, knifeId) async* {
  final repo = ref.watch(sessionRepositoryProvider);
  await for (final all in repo.watchAll()) {
    yield all.where((s) => s.knifeId == knifeId).toList();
  }
});
