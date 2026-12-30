import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/map_link.dart';

void main() {
  const address = 'Çiğdem Mah. Şöför Sok. No: 1 & 2, Kadıköy, İstanbul';
  final launch = MapLink.launch;

  tearDown(() {
    MapLink.launch = launch;
    debugDefaultTargetPlatformOverride = null;
  });

  for (final (platform, start, name) in const [
    (TargetPlatform.android, 'https://www.google.com/maps/search/?', 'query'),
    (TargetPlatform.iOS, 'https://maps.apple.com/?', 'q'),
  ]) {
    test('FR-23: ${platform.name} harita adresi; Türkçe harf ve boşluk bozulmaz', () async {
      debugDefaultTargetPlatformOverride = platform;
      late Uri opened;
      MapLink.launch = (url) async {
        opened = url;
        return true;
      };

      expect(await MapLink.open(address), isTrue);

      expect(opened.toString(), startsWith(start));
      expect(opened.queryParameters, {
        if (platform == TargetPlatform.android) 'api': '1',
        name: address,
      });
    });
  }

  test('FR-23: harita uygulaması yoksa veya açılırken hata olursa false döner', () async {
    MapLink.launch = (_) async => false;
    expect(await MapLink.open(address), isFalse);

    MapLink.launch = (_) async => throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    expect(await MapLink.open(address), isFalse);
  });
}
