import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/phone_link.dart';

void main() {
  const phone = '+905550000009';
  final launch = PhoneLink.launch;

  tearDown(() => PhoneLink.launch = launch);

  test('numara arama uygulamasının adresiyle açılır', () async {
    late Uri opened;
    PhoneLink.launch = (url) async {
      opened = url;
      return true;
    };

    expect(await PhoneLink.open(phone), isTrue);
    expect('$opened', 'tel:+905550000009');
  });

  test('arama uygulaması yoksa veya açılırken hata olursa false döner', () async {
    PhoneLink.launch = (_) async => false;
    expect(await PhoneLink.open(phone), isFalse);

    PhoneLink.launch = (_) async => throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    expect(await PhoneLink.open(phone), isFalse);
  });
}
