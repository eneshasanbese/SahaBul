import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Seçilen dosya resim olarak açılamadı.
class UnreadablePhoto implements Exception {
  const UnreadablePhoto();
}

/// Galeriden fotoğraf seçer ve backend'in kabul ettiği JPEG'e çevirir (docs/03, Fotoğraflar).
abstract final class PhotoPicker {
  static const maxBytes = 1000 * 1000;
  static const maxSide = 1280;
  static const _qualities = [85, 70, 55];

  /// Fotoğrafın baytları; seçilmezse `null`. Testler değiştirir.
  static Future<Uint8List?> Function() pick = _pick;

  /// Gönderilecek JPEG. Uzun sürebildiği için ayrı isolate'te çalışır; testler
  /// değiştirir.
  static Future<Uint8List> Function(Uint8List bytes) prepare = _prepare;

  static Future<Uint8List?> _pick() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: maxSide.toDouble(),
        maxHeight: maxSide.toDouble(),
        imageQuality: _qualities.first,
      );
      return await file?.readAsBytes();
    } on PlatformException {
      throw const UnreadablePhoto();
    }
  }

  static Future<Uint8List> _prepare(Uint8List bytes) => compute(toJpeg, bytes);

  @visibleForTesting
  static Uint8List toJpeg(Uint8List bytes) {
    if (_isJpeg(bytes) && bytes.length <= maxBytes) return bytes;

    var image = _decode(bytes);
    for (final quality in _qualities) {
      final jpeg = img.encodeJpg(image, quality: quality);
      if (jpeg.length <= maxBytes) return jpeg;
    }
    while (true) {
      image = _resize(image, width: image.width * 3 ~/ 4);
      final jpeg = img.encodeJpg(image, quality: _qualities.last);
      if (jpeg.length <= maxBytes) return jpeg;
    }
  }

  static bool _isJpeg(Uint8List bytes) => bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xD8;

  /// Resmi dik, saydamsız ve en çok [maxSide] kenarlı açar.
  static img.Image _decode(Uint8List bytes) {
    img.Image? decoded;
    try {
      decoded = img.decodeImage(bytes);
    } on Object {
      // Paket, bozuk dosyada türü belirsiz hatalar fırlatır.
      throw const UnreadablePhoto();
    }
    if (decoded == null) throw const UnreadablePhoto();

    final image = _onWhite(img.bakeOrientation(decoded));
    final img.Image(:width, :height) = image;
    if (width <= maxSide && height <= maxSide) return image;
    return width >= height ? _resize(image, width: maxSide) : _resize(image, height: maxSide);
  }

  static img.Image _onWhite(img.Image image) {
    if (!image.hasAlpha && !image.hasPalette) return image;
    final white = img.Image(width: image.width, height: image.height)
      ..clear(img.ColorRgb8(255, 255, 255));
    return img.compositeImage(white, image);
  }

  /// Verilmeyen kenar, oranı koruyacak kadar olur.
  static img.Image _resize(img.Image image, {int? width, int? height}) =>
      img.copyResize(image, width: width, height: height, interpolation: img.Interpolation.average);
}
