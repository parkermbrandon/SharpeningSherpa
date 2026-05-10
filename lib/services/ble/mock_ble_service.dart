import 'dart:async';
import 'dart:math';

import 'ble_service.dart';

/// Synthetic [BleService] for development.
///
/// Emits a slow sine wave around the configured target angle with realistic
/// jitter (~0.3° stddev) at ~50 Hz. Battery starts at 87% and drops 1% every
/// 60 seconds. `connect()` flips state to connected after ~1 s.
class MockBleService implements BleService {
  MockBleService({
    double initialTargetAngle = 20.0,
    double toleranceBand = 1.0,
    int initialBatteryPct = 87,
    Random? random,
  })  : _targetAngle = initialTargetAngle,
        _toleranceBand = toleranceBand,
        _batteryPct = initialBatteryPct,
        _random = random ?? Random();

  static const Duration _angleTickPeriod = Duration(milliseconds: 20); // 50 Hz
  static const Duration _batteryTickPeriod = Duration(seconds: 60);
  static const double _angleNoiseStdDev = 0.3;
  static const double _angleSwingDeg = 1.5;
  static const Duration _angleSwingPeriod = Duration(seconds: 4);

  final Random _random;

  double _targetAngle;
  double _toleranceBand;
  int _batteryPct;

  final _angleController = StreamController<double>.broadcast();
  final _batteryController = StreamController<int>.broadcast();
  final _connectionController =
      StreamController<BleConnectionState>.broadcast();
  final _sessionStateController = StreamController<SessionState>.broadcast();

  Timer? _angleTimer;
  Timer? _batteryTimer;
  DateTime? _angleStartedAt;
  bool _disposed = false;

  @override
  Stream<double> get angleStream => _angleController.stream;

  @override
  Stream<int> get batteryLevelStream => _batteryController.stream;

  @override
  Stream<BleConnectionState> get connectionStateStream =>
      _connectionController.stream;

  @override
  Stream<SessionState> get sessionStateStream =>
      _sessionStateController.stream;

  @override
  Future<void> connect() async {
    _ensureNotDisposed();
    _connectionController.add(BleConnectionState.connecting);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (_disposed) return;
    _connectionController.add(BleConnectionState.connected);
    _sessionStateController.add(SessionState.idle);
    _batteryController.add(_batteryPct);
    _startAngleStream();
    _startBatteryDrain();
  }

  @override
  Future<void> disconnect() async {
    _ensureNotDisposed();
    _connectionController.add(BleConnectionState.disconnecting);
    _angleTimer?.cancel();
    _batteryTimer?.cancel();
    _angleTimer = null;
    _batteryTimer = null;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (_disposed) return;
    _connectionController.add(BleConnectionState.disconnected);
  }

  @override
  Future<void> setTargetAngle(double degrees) async {
    _targetAngle = degrees;
  }

  @override
  Future<void> setToleranceBand(double degrees) async {
    _toleranceBand = degrees;
  }

  @override
  Future<void> sendCalibrationCommand(CalibrationCommand cmd) async {
    switch (cmd) {
      case CalibrationCommand.zero:
        _sessionStateController.add(SessionState.calibrating);
        await Future<void>.delayed(const Duration(seconds: 2));
        if (_disposed) return;
        _sessionStateController.add(SessionState.idle);
      case CalibrationCommand.reset:
        _angleStartedAt = DateTime.now();
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _angleTimer?.cancel();
    _batteryTimer?.cancel();
    await _angleController.close();
    await _batteryController.close();
    await _connectionController.close();
    await _sessionStateController.close();
  }

  void _startAngleStream() {
    _angleTimer?.cancel();
    _angleStartedAt = DateTime.now();
    _angleTimer = Timer.periodic(_angleTickPeriod, (_) {
      if (_disposed) return;
      final elapsedMs =
          DateTime.now().difference(_angleStartedAt!).inMilliseconds;
      final phase =
          2 * pi * (elapsedMs / _angleSwingPeriod.inMilliseconds);
      final swing = sin(phase) * _angleSwingDeg;
      final noise = _gaussianNoise() * _angleNoiseStdDev;
      _angleController.add(_targetAngle + swing + noise);
    });
  }

  void _startBatteryDrain() {
    _batteryTimer?.cancel();
    _batteryTimer = Timer.periodic(_batteryTickPeriod, (_) {
      if (_disposed) return;
      if (_batteryPct > 0) {
        _batteryPct -= 1;
        _batteryController.add(_batteryPct);
      }
    });
  }

  /// Box-Muller transform → ~N(0, 1).
  double _gaussianNoise() {
    final u1 = max(_random.nextDouble(), 1e-12);
    final u2 = _random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('MockBleService used after dispose()');
    }
  }

  // Keep tolerance reachable so analyzer doesn't flag it as unused.
  // ignore: unused_element
  double get _currentTolerance => _toleranceBand;
}
