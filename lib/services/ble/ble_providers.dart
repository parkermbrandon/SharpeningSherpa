import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ble_service.dart';
import 'mock_ble_service.dart';

/// Active [BleService] for the app. Defaults to [MockBleService]; override
/// in tests via `ProviderScope(overrides: [bleServiceProvider.overrideWithValue(...)])`.
final bleServiceProvider = Provider<BleService>((ref) {
  final service = MockBleService();
  // Kick off connection so streams have data immediately for placeholders.
  service.connect();
  ref.onDispose(service.dispose);
  return service;
});

final angleStreamProvider = StreamProvider<double>((ref) {
  return ref.watch(bleServiceProvider).angleStream;
});

final connectionStateProvider = StreamProvider<BleConnectionState>((ref) {
  return ref.watch(bleServiceProvider).connectionStateStream;
});

final batteryLevelProvider = StreamProvider<int>((ref) {
  return ref.watch(bleServiceProvider).batteryLevelStream;
});

final sessionStateProvider = StreamProvider<SessionState>((ref) {
  return ref.watch(bleServiceProvider).sessionStateStream;
});
