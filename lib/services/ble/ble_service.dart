import 'dart:async';

/// Connection lifecycle for the trainer device.
///
/// Named `BleConnectionState` rather than the spec's `ConnectionState` to
/// avoid colliding with Flutter's built-in `ConnectionState` (used by
/// `AsyncSnapshot` / `FutureBuilder`). The provider exposed in
/// `ble_providers.dart` follows the same convention.
enum BleConnectionState { disconnected, connecting, connected, disconnecting }

/// Session state reported by the device's Session State characteristic.
enum SessionState { idle, calibrating, sharpening, paused }

/// Calibration command opcodes (written to Calibration Command characteristic).
enum CalibrationCommand {
  zero(0x01),
  reset(0x02);

  const CalibrationCommand(this.opcode);
  final int opcode;
}

/// Abstract trainer-device interface. The mock implementation drives the
/// app from a synthetic stream during development; the real implementation
/// (turn-2+) talks to the firmware over BLE.
abstract class BleService {
  Future<void> connect();
  Future<void> disconnect();

  /// Live bevel angle in degrees, post-decode.
  Stream<double> get angleStream;

  /// Most recent battery percentage.
  Stream<int> get batteryLevelStream;

  /// Connection lifecycle.
  Stream<BleConnectionState> get connectionStateStream;

  /// Session state pushed by the device.
  Stream<SessionState> get sessionStateStream;

  Future<void> setTargetAngle(double degrees);
  Future<void> setToleranceBand(double degrees);
  Future<void> sendCalibrationCommand(CalibrationCommand cmd);

  /// Release resources. Idempotent.
  Future<void> dispose();
}
