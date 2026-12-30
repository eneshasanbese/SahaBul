import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Adresi telefonun harita uygulamasında açar (FR-23).
abstract final class MapLink {
  /// Testler değiştirir.
  static Future<bool> Function(Uri url) launch = _launch;

  /// Harita açılamazsa `false` döner.
  static Future<bool> open(String address) async {
    final url = defaultTargetPlatform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', {'q': address})
        : Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': address});
    try {
      return await launch(url);
    } on Exception {
      return false;
    }
  }

  static Future<bool> _launch(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);
}
