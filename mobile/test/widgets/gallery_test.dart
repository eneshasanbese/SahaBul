import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/theme/app_theme.dart';

import '../support/gallery.dart';
import '../support/screen.dart';

/// Prompt 05'in Bileşenler tablosundaki 74 ad ve sonraki prompt'ların bileşenleri.
const _names = {
  // text
  'Ana başlık',
  'İç başlık',
  'İç başlık, pasif geri',
  'İç başlık, simgesiz',
  'İlerleme çizgisi',
  'Sekme çubuğu',
  'Ayrıntı başlığı',
  'Bölüm başlığı',
  'Açıklama',
  'Düz yazı',
  'Not',
  'Bağlantı',
  'Pasif bağlantı',
  'Ortalı satır',
  // buttons
  'Ana düğme',
  'Tehlikeli düğme',
  'İkincil düğme çifti',
  'Pasif ikincil düğme',
  'Simgeli bağlantı',
  'Şikâyet bayrağı',
  'Başlık bayrağı',
  // fields
  'Alan',
  'Hatalı alan',
  'Pasif alan',
  'Metin alanı',
  'Yıldız seçici',
  'Parola alanı',
  'Telefon alanı',
  'Kod alanı',
  'Hatalı kod alanı',
  'Alan çifti',
  'Seçim alanı',
  'Pasif seçim alanı',
  'Parçalı seçici',
  'Arama alanı',
  'Filtre satırı',
  'Filtre etiketi',
  'Onay kutusu',
  'Satır formu',
  'Anahtar satırı',
  'Ay takvimi',
  'Gün seçici',
  // cards
  'Kart',
  'Bilgi kutusu',
  'Simgeli bilgi kutusu',
  'Bilgi kartı',
  'Satır kartı',
  'Satır',
  'Değerli satır',
  'Etiketli satır',
  'Çıkış satırı',
  'Tehlikeli satır',
  'Dış bağlantı satırı',
  'Rol etiketi',
  'Durum etiketi',
  'Kayıt satırı',
  'Saha kartı',
  'Favori saha kartı',
  'Görünmeyen favori kartı',
  'Puan satırı',
  'Yıldızlar',
  'Puan özeti',
  'Yorum kartı',
  'Cevap listesi',
  'Alıntı kutusu',
  'Rezervasyon kartı',
  'İlan kartı',
  'İstek kartı',
  'Aranan oyuncular kartı',
  'Gelen istek kartı',
  'Davet kartı',
  'İşletme kartı',
  'Kullanıcı kartı',
  'Şikâyet kartı',
  'Durum kartı',
  'Kişi satırı',
  // pitch
  'Fotoğraf ızgarası',
  'İşletme saha kartı',
  'Gün saati satırı',
  'Fotoğraf alanı',
  'Puan bağlantısı',
  'Özellik etiketi',
  'Adres kartı',
  'Fiyat kartı',
  'Saat kutuları',
  // calendar
  'Gün özeti',
  'Saat satırı',
  'Saat arası notu',
  // bars
  'Şerit',
  'Bilgi şeridi',
  'Seçim çubuğu',
  'Alt çubuk',
  // sheets
  'Pencere',
  'Kayan form penceresi',
  'Test kartı satırı',
  'Seçenek satırı',
  'Seçim penceresi',
  'Onay penceresi',
  'Karar penceresi',
  'Çakışma penceresi',
  // states
  'Durum görünümü',
  'Bekleyen durum görünümü',
  'İskelet',
  'Küçük yükleniyor işareti',
  // account
  'Giriş başlığı',
  'Açılış görünümü',
  'Yükleniyor işareti',
  'Profil başı',
  'Doluluk kartı',
  'Gelir kartı',
  'Doluluk tablosu',
  'Gün başlığı',
  'Bildirim kartı',
  'Okunmamış bildirim kartı',
};

void main() {
  test('FR-65: 114 bileşenin hepsi galeridedir', () {
    expect(_names, hasLength(114));
    expect(gallery.keys.toSet(), _names);
  });

  for (final width in [320.0, 360.0, 1000.0]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        testWidgets('FR-65: $width genişlik, $textScale kat yazı, ${theme.brightness.name} tema '
            'taşma vermez', (tester) async {
          setScreen(tester, Size(width, 640), textScale: textScale);
          for (final MapEntry(key: name, value: item) in gallery.entries) {
            await pumpScreen(tester, _GalleryScreen(item, key: ValueKey(name)), theme: theme);
            item.open?.call(tester.element(find.byType(_GalleryPage)));
            // Yükleniyor işareti hiç durmadığı için `pumpAndSettle` kullanılmaz.
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));

            expect(tester.takeException(), isNull, reason: name);
            _expectNoClippedText(tester, name);

            await tester.pumpWidget(const SizedBox());
          }
        });
      }
    }
  }
}

/// Yüksekliği sabit kutudaki uzun yazı hata vermeden kesilir; bu yüzden ayrıca bakılır.
void _expectNoClippedText(WidgetTester tester, String name) {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    if (paragraph.maxLines != null) continue;
    final text = paragraph.text.toPlainText();
    final needed = paragraph.textSize;
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(needed.height - 0.5),
      reason: '$name: $text',
    );
    expect(paragraph.size.width, greaterThanOrEqualTo(needed.width - 0.5), reason: '$name: $text');
  }
}

class _GalleryScreen extends StatelessWidget {
  const _GalleryScreen(this.item, {super.key});

  final GalleryItem item;

  @override
  Widget build(BuildContext context) => Scaffold(body: _GalleryPage(item));
}

class _GalleryPage extends StatelessWidget {
  const _GalleryPage(this.item);

  final GalleryItem item;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: item.fullWidth ? null : const EdgeInsets.all(18),
    child: SizedBox(
      width: double.infinity,
      child: Align(alignment: Alignment.topLeft, child: item.build?.call(context)),
    ),
  );
}
