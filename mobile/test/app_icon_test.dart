import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

import '../tool/app_icon.dart';

const _res = 'android/app/src/main/res';

/// Uygulama simgesinin dosyaları (docs/05, Uygulama simgesi).
void main() {
  for (final (density, size) in const [
    ('mdpi', 48),
    ('hdpi', 72),
    ('xhdpi', 96),
    ('xxhdpi', 144),
    ('xxxhdpi', 192),
  ]) {
    test('$density simgesi betiğin çizdiğiyle aynıdır, köşeleri saydamdır', () {
      final file = File('$_res/mipmap-$density/ic_launcher.png').readAsBytesSync();
      expect(file, encodePng(drawAppIcon(size)));

      final icon = decodePng(file)!;
      expect((icon.width, icon.height), (size, size));
      for (final (x, y) in [(0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)]) {
        expect(icon.getPixel(x, y).a, 0);
      }
    });
  }

  test('çizim docs/05 ölçülerindedir', () {
    // 72 birimlik alanın her birimi on piksel; (36, 36) ortadır.
    final icon = drawAppIcon(720);
    List<num> at(double x, double y) {
      final pixel = icon.getPixel((x * 10).floor(), (y * 10).floor());
      return [pixel.r, pixel.g, pixel.b, pixel.a];
    }

    const white = [255, 255, 255, 255];
    const green = [0x12, 0x63, 0x3D, 255];

    // Zemin kenardan 2 içeride, köşeleri 15.
    expect(at(1.8, 30)[3], 0);
    expect(at(2.2, 30), green);
    expect(at(6.2, 6.2)[3], 0);
    expect(at(6.6, 6.6), green);

    // Dikey çizgi: kalınlığı 4, zeminin üstünden altına.
    expect(at(36, 2.2), white);
    expect(at(36, 69.8), white);
    expect(at(34.2, 10), white);
    expect(at(33.8, 10), green);

    // Daire: yarıçapı 20, kalınlığı 4.
    expect(at(13.8, 36), green);
    expect(at(14.2, 36), white);
    expect(at(17.8, 36), white);
    expect(at(18.2, 36), green);

    // Nokta: yarıçapı 5,5.
    expect(at(30.7, 36), white);
    expect(at(30.3, 36), green);
  });

  test('uyarlanan simgenin üç katmanı vardır', () {
    final icon = File('$_res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    expect(icon, contains('<background android:drawable="@color/launcher_background" />'));
    for (final layer in ['foreground', 'monochrome']) {
      expect(icon, contains('<$layer android:drawable="@drawable/ic_launcher_foreground" />'));
    }

    final colors = File('$_res/values/colors.xml').readAsStringSync();
    expect(colors, contains('<color name="launcher_background">#12633D</color>'));
  });
}
