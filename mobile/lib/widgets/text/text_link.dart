import 'package:flutter/foundation.dart';

/// Bir yazının veya başlığın yanındaki bağlantının değerleri.
class TextLink {
  const TextLink(this.text, this.onTap);

  final String text;
  final VoidCallback onTap;
}
