import 'dart:io';
import 'dart:math';

import 'package:image/image.dart';

/// Android 7 simgelerini yazar; `mobile/` içinde `dart run tool/app_icon.dart` ile çalışır.
///
/// Ölçüler docs/05'in "Uygulama simgesi" başlığındadır. Android 8 ve üstünün simgesi
/// `res/drawable/ic_launcher_foreground.xml`'dedir; çizim değişirse ikisi de değişir.
void main() {
  const sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
  for (final MapEntry(key: density, value: size) in sizes.entries) {
    File('android/app/src/main/res/mipmap-$density/ic_launcher.png')
        .writeAsBytesSync(encodePng(drawAppIcon(size)));
  }
}

const _ground = (0x12, 0x63, 0x3D);

/// Simgenin kenarı, docs/05'in birimiyle.
const _side = 72.0;
const _groundInset = 2.0;
const _groundCorner = 15.0;
const _lineWidth = 4.0;
const _circleRadius = 20.0;
const _dotRadius = 5.5;

/// Kenarı [size] piksel olan simge.
Image drawAppIcon(int size) {
  final image = Image(width: size, height: size, numChannels: 4);
  final pixel = _side / size;

  /// Kenarına uzaklığı [distance] olan (içerideyse eksi) şeklin pikseli kaplama oranı;
  /// kenarları yumuşatır.
  double coverage(double distance) => (0.5 - distance / pixel).clamp(0, 1).toDouble();

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      // Pikselin ortasının simgenin ortasına uzaklığı.
      final dx = (x + 0.5) * pixel - _side / 2;
      final dy = (y + 0.5) * pixel - _side / 2;
      final radius = sqrt(dx * dx + dy * dy);

      final ground = coverage(_toGround(dx, dy));
      final line = [
        coverage(dx.abs() - _lineWidth / 2),
        coverage((radius - _circleRadius).abs() - _lineWidth / 2),
        coverage(radius - _dotRadius),
      ].reduce(max);

      int blend(int color) => (color + (255 - color) * line).round();
      final (red, green, blue) = _ground;
      image.setPixelRgba(x, y, blend(red), blend(green), blend(blue), (255 * ground).round());
    }
  }
  return image;
}

/// Köşeleri yuvarlak zeminin kenarına uzaklık; içeride eksidir.
double _toGround(double dx, double dy) {
  const cornerCenter = _side / 2 - _groundInset - _groundCorner;
  final x = dx.abs() - cornerCenter;
  final y = dy.abs() - cornerCenter;
  final outside = sqrt(pow(max(x, 0), 2) + pow(max(y, 0), 2));
  return outside + min(max(x, y), 0) - _groundCorner;
}
