// GATT contract for the Sherpa S1 trainer device.
//
// The contract here is **tentative** — firmware is not yet written, and
// these UUIDs / encodings will be revisited when firmware lands. Keep all
// UUID and protocol references in this file so future updates are local.

class GattService {
  GattService._();

  /// Sharpening Sherpa Trainer service.
  static const String trainerService = 'f7a30001-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Standard Battery Service.
  static const String batteryService = '0000180f-0000-1000-8000-00805f9b34fb';
}

class GattCharacteristic {
  GattCharacteristic._();

  /// Notify, int16 big-endian, degrees × 100, ~50 Hz.
  static const String angleStream = 'f7a30002-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Read/Write, int16 big-endian, degrees × 100.
  static const String targetAngle = 'f7a30003-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Read/Write, uint8, degrees × 10.
  static const String toleranceBand = 'f7a30004-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Write, uint8 enum: 0x01 = zero, 0x02 = reset.
  static const String calibrationCommand =
      'f7a30005-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Notify, uint8 enum: 0=idle, 1=calibrating, 2=sharpening, 3=paused.
  static const String sessionState = 'f7a30006-9c8e-4a4a-8e3a-7d3f8f5b1a01';

  /// Standard Battery Level (uint8 percentage).
  static const String batteryLevel = '00002a19-0000-1000-8000-00805f9b34fb';
}

/// Encoding helpers for the angle stream / target angle payloads
/// (int16 big-endian, degrees × 100).
class AngleCodec {
  AngleCodec._();

  static const int scale = 100;

  static double decode(List<int> bytes) {
    if (bytes.length < 2) {
      throw FormatException('expected 2 bytes for angle, got ${bytes.length}');
    }
    final raw = (bytes[0] << 8) | bytes[1];
    final signed = raw >= 0x8000 ? raw - 0x10000 : raw;
    return signed / scale;
  }

  static List<int> encode(double degrees) {
    final raw = (degrees * scale).round();
    final unsigned = raw < 0 ? raw + 0x10000 : raw;
    return [(unsigned >> 8) & 0xff, unsigned & 0xff];
  }
}

/// Encoding for the tolerance band (uint8, degrees × 10).
class ToleranceCodec {
  ToleranceCodec._();

  static const int scale = 10;

  static double decode(int byte) => byte / scale;
  static int encode(double degrees) => (degrees * scale).round() & 0xff;
}
