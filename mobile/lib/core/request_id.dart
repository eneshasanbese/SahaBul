import 'dart:math';

/// Ödeme denemesinin kimliği; bağlantı koparsa sonuç bununla sorulur (FR-38).
abstract final class RequestId {
  static final _random = Random.secure();

  /// Rastgele, sürüm 4 UUID.
  static String create() {
    final bytes = List.generate(16, (_) => _random.nextInt(256));
    bytes[6] = bytes[6] & 0x0f | 0x40;
    bytes[8] = bytes[8] & 0x3f | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return [
      for (final (start, end) in const [(0, 8), (8, 12), (12, 16), (16, 20), (20, 32)])
        hex.substring(start, end),
    ].join('-');
  }
}
