import 'package:url_launcher/url_launcher.dart';

/// Numarayı telefonun arama uygulamasında açar; aramayı kişi başlatır.
abstract final class PhoneLink {
  /// Testler değiştirir.
  static Future<bool> Function(Uri url) launch = _launch;

  /// [phone] "+90" ile başlar. Arama uygulaması açılamazsa `false` döner.
  static Future<bool> open(String phone) async {
    try {
      return await launch(Uri(scheme: 'tel', path: phone));
    } on Exception {
      return false;
    }
  }

  static Future<bool> _launch(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);
}
