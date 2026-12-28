import 'dart:collection';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Telefonun güvenli deposunu, okuma, yazma ve silmede hata verecek hâle getirir.
void breakSecureStorage() => FlutterSecureStorage.setMockInitialValues(_BrokenValues());

class _BrokenValues extends MapBase<String, String> {
  static Never _fail() => throw PlatformException(code: 'broken');

  @override
  String? operator [](Object? key) => _fail();

  @override
  void operator []=(String key, String value) => _fail();

  @override
  String? remove(Object? key) => _fail();

  @override
  void clear() => _fail();

  @override
  Iterable<String> get keys => _fail();
}
