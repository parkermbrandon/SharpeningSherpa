import 'dart:async';

import 'ble_service.dart';

/// Stub for the real flutter_blue_plus-backed BleService.
///
/// All methods throw [UnimplementedError] until firmware lands and the GATT
/// contract in `gatt_constants.dart` is confirmed. See the kickoff doc for
/// the turn-2+ scope; until then [MockBleService] drives the app.
class RealBleService implements BleService {
  // TODO(turn-2+): wire flutter_blue_plus to the trainer service in
  // gatt_constants.dart. Subscribe to the angle / battery / session-state
  // characteristics, decode payloads via AngleCodec / ToleranceCodec, and
  // feed the broadcast streams below. Handle scan, connect, MTU negotiation,
  // permissions, and reconnect-on-drop.

  @override
  Stream<double> get angleStream =>
      throw UnimplementedError('RealBleService.angleStream not implemented');

  @override
  Stream<int> get batteryLevelStream => throw UnimplementedError(
        'RealBleService.batteryLevelStream not implemented',
      );

  @override
  Stream<BleConnectionState> get connectionStateStream =>
      throw UnimplementedError(
        'RealBleService.connectionStateStream not implemented',
      );

  @override
  Stream<SessionState> get sessionStateStream => throw UnimplementedError(
        'RealBleService.sessionStateStream not implemented',
      );

  @override
  Future<void> connect() =>
      throw UnimplementedError('RealBleService.connect not implemented');

  @override
  Future<void> disconnect() =>
      throw UnimplementedError('RealBleService.disconnect not implemented');

  @override
  Future<void> setTargetAngle(double degrees) => throw UnimplementedError(
        'RealBleService.setTargetAngle not implemented',
      );

  @override
  Future<void> setToleranceBand(double degrees) => throw UnimplementedError(
        'RealBleService.setToleranceBand not implemented',
      );

  @override
  Future<void> sendCalibrationCommand(CalibrationCommand cmd) =>
      throw UnimplementedError(
        'RealBleService.sendCalibrationCommand not implemented',
      );

  /// No-op rather than throwing `UnimplementedError`: callers (notably
  /// `ref.onDispose(service.dispose)` in `ble_providers.dart`) must be
  /// safe to invoke during teardown even when this stub is active. The
  /// rest of the interface still throws as the spec requires.
  @override
  Future<void> dispose() async {}
}
