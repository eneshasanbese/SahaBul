import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sahabul/widgets/cards/app_photo.dart';

/// 1 × 1 piksellik PNG.
const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

/// Bütün test dosyalarından önce çalışır.
///
/// `TestWidgetsFlutterBinding` burada açılmaz: açılırsa Flutter bütün testlerde
/// HTTP'yi sahte 400 cevabına bağlar ve `api_client_test` bozulur.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await _loadRoboto();
  AppPhoto.source = (_) => MemoryImage(base64Decode(_pixel));
  await testMain();
}

/// Test yazı tipi harfleri gerçekten geniş çizer ve olmayan taşmaları gösterir.
Future<void> _loadRoboto() {
  final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['regular', 'medium', 'bold']) {
    loader.addFont(File('$fonts/roboto-$weight.ttf').readAsBytes().then(ByteData.sublistView));
  }
  return loader.load();
}
