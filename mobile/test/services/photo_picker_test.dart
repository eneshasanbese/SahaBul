import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sahabul/services/photo_picker.dart';

void main() {
  bool isJpeg(Uint8List bytes) => bytes[0] == 0xFF && bytes[1] == 0xD8;

  img.Image noise(int width, int height) {
    final random = Random(1);
    final image = img.Image(width: width, height: height);
    for (final pixel in image) {
      pixel.setRgb(random.nextInt(256), random.nextInt(256), random.nextInt(256));
    }
    return image;
  }

  test('FR-15: saydam PNG beyaz zeminli JPEG olur', () async {
    final transparent = img.Image(width: 200, height: 100, numChannels: 4);
    final jpeg = await PhotoPicker.prepare(img.encodePng(transparent));

    expect(isJpeg(jpeg), isTrue);
    final image = img.decodeJpg(jpeg)!;
    expect((image.width, image.height), (200, 100));
    final img.Pixel(:r, :g, :b) = image.getPixel(50, 50);
    expect([r, g, b], everyElement(greaterThan(250)));
  });

  test('saydam yerin kenarı küçülürken kararmaz', () {
    final striped = img.Image(width: 2560, height: 16, numChannels: 4);
    for (final pixel in striped) {
      if (pixel.x.isEven) pixel.setRgba(255, 255, 255, 255);
    }
    final image = img.decodeJpg(PhotoPicker.toJpeg(img.encodePng(striped)))!;
    expect(image.getPixel(600, 4).r, greaterThan(250));
  });

  test('küçük JPEG\'in baytları değişmez', () {
    final jpeg = img.encodeJpg(img.Image(width: 50, height: 50));
    expect(identical(PhotoPicker.toJpeg(jpeg), jpeg), isTrue);
  });

  test('uzun kenar 1280\'e iner, oran korunur', () {
    for (final (size, expected) in [((1000, 2400), (533, 1280)), ((2400, 1000), (1280, 533))]) {
      final (width, height) = size;
      final png = img.encodePng(img.Image(width: width, height: height));
      final image = img.decodeJpg(PhotoPicker.toJpeg(png))!;
      expect((image.width, image.height), expected);
    }
  });

  test('1 MB\'ı aşan resim küçülür', () {
    final original = img.encodeJpg(noise(1280, 1280), quality: 95);
    expect(original.length, greaterThan(PhotoPicker.maxBytes));

    final jpeg = PhotoPicker.toJpeg(original);
    expect(isJpeg(jpeg), isTrue);
    expect(jpeg.length, lessThanOrEqualTo(PhotoPicker.maxBytes));
  });

  test('önce kalite düşer, ölçü yetmezse küçülür', () {
    final jpeg = PhotoPicker.toJpeg(img.encodePng(noise(1000, 1000)));
    expect(jpeg.length, lessThanOrEqualTo(PhotoPicker.maxBytes));
    expect(img.decodeJpg(jpeg)!.width, 1000);
  });

  test('yan çekilmiş fotoğraf dik açılır', () {
    final photo = noise(1000, 800)..exif.imageIfd.orientation = 6;
    final original = img.encodeJpg(photo, quality: 100);
    expect(original.length, greaterThan(PhotoPicker.maxBytes));

    final image = img.decodeJpg(PhotoPicker.toJpeg(original))!;
    expect((image.width, image.height), (800, 1000));
    expect(image.exif.imageIfd.orientation ?? 1, 1);
  });

  test('yönü yazan saydam WebP de dik açılır', () {
    final photo = img.Image(width: 60, height: 40, numChannels: 4)..exif.imageIfd.orientation = 6;
    final image = img.decodeJpg(PhotoPicker.toJpeg(img.encodeWebP(photo)))!;
    expect((image.width, image.height), (40, 60));
  });

  test('boş ve bozuk dosya açılamaz', () {
    final png = img.encodePng(noise(40, 40));
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList([1, 2, 3, 4]),
      Uint8List.sublistView(png, 0, 30),
    ]) {
      expect(() => PhotoPicker.toJpeg(bytes), throwsA(isA<UnreadablePhoto>()));
    }
  });
}
