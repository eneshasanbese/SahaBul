import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/core/theme/app_theme.dart';

/// docs/05, Temalar tablosu: renk, açık tema, karanlık tema.
final _table = <(String, Color Function(AppColors), int, int)>[
  ('Ana düğme ve seçili adım', (c) => c.primary, 0xFF12633D, 0xFF4CD08A),
  ('Ana düğmenin yazısı', (c) => c.onPrimary, 0xFFFFFFFF, 0xFF08140D),
  ('Bağlantı, seçili menü ve simge', (c) => c.link, 0xFF12633D, 0xFF5FDA9A),
  ('Kart ve form zemini', (c) => c.surface, 0xFFFFFFFF, 0xFF18211C),
  ('Liste ekranlarının zemini', (c) => c.listBackground, 0xFFF5F7F5, 0xFF101713),
  ('İkincil zemin', (c) => c.surfaceSecondary, 0xFFEDF1EE, 0xFF222E27),
  ('Çizgi ve kart kenarı', (c) => c.border, 0xFFDDE4DF, 0xFF2B3931),
  ('Alan kenarı', (c) => c.fieldBorder, 0xFFC4CEC7, 0xFF475A4F),
  ('Ana yazı', (c) => c.text, 0xFF17211B, 0xFFEEF4F0),
  ('Alan başlığı ve ikinci yazı', (c) => c.textSecondary, 0xFF3B4A41, 0xFFC6D3CB),
  ('Soluk yazı', (c) => c.textMuted, 0xFF5C6B62, 0xFFA3B2A9),
  ('Alan içi ipucu', (c) => c.hint, 0xFF6B7970, 0xFF93A399),
  ('Bilgi kutusu ve rol etiketi', (c) => c.infoBox, 0xFFE0EEE5, 0xFF1F3A2B),
  ('Okunmamış bildirim zemini', (c) => c.unreadBackground, 0xFFEAF4EE, 0xFF1C3024),
  ('Okunmamış bildirim kenarı', (c) => c.unreadBorder, 0xFFB9D6C5, 0xFF335843),
  ('Hata ve çıkış', (c) => c.danger, 0xFFB3261E, 0xFFFF9A92),
  ('Rozet', (c) => c.badge, 0xFFB3261E, 0xFFF2B632),
  ('Rozet yazısı', (c) => c.onBadge, 0xFFFFFFFF, 0xFF1C1606),
  ('Puan yıldızı', (c) => c.ratingStar, 0xFFB7791F, 0xFFF2B632),
  ('Doluluk 1 (%0–20)', (c) => c.occupancy1, 0xFFE3EDE7, 0xFF26332C),
  ('Doluluk 2 (%21–40)', (c) => c.occupancy2, 0xFFBCD8C8, 0xFF254B38),
  ('Doluluk 3 (%41–60)', (c) => c.occupancy3, 0xFF8ABB9F, 0xFF2C6A4B),
  ('Doluluk 4 (%61–80)', (c) => c.occupancy4, 0xFF3F8260, 0xFF3FA273),
  ('Doluluk 5 (%81–100)', (c) => c.occupancy5, 0xFF12633D, 0xFF4CD08A),
  ("Doluluk 4 ve 5'in yazısı", (c) => c.onOccupancyHigh, 0xFFFFFFFF, 0xFF08140D),
  ('Şerit zemini', (c) => c.snackBackground, 0xFF17211B, 0xFFEEF4F0),
  ('Şerit yazısı', (c) => c.snackText, 0xFFEEF4F0, 0xFF17211B),
  ('Şerit düğmesi', (c) => c.snackAction, 0xFF5FDA9A, 0xFF12633D),
  ('Açılış ve Giriş başlığının zemini', (c) => c.brandBackground, 0xFF12633D, 0xFF14301F),
  ('Açılış ve Giriş başlığının yazısı', (c) => c.onBrand, 0xFFFFFFFF, 0xFFEEF4F0),
  ('Seçili parçanın zemini', (c) => c.segment, 0xFFFFFFFF, 0xFF4CD08A),
  ('Seçili parçanın yazısı', (c) => c.onSegment, 0xFF12633D, 0xFF08140D),
  ('Giriş başlığındaki saha çizgisi', (c) => c.brandLine, 0x47FFFFFF, 0xBFF2B632),
];

void main() {
  test('FR-74: iki temanın 33 rengi docs/05 ile aynıdır', () {
    expect(_table, hasLength(33));
    for (final (name, read, light, dark) in _table) {
      expect(read(AppColors.light), Color(light), reason: '$name, açık');
      expect(read(AppColors.dark), Color(dark), reason: '$name, karanlık');
    }
  });

  for (final (theme, colors) in [
    (AppTheme.light, AppColors.light),
    (AppTheme.dark, AppColors.dark),
  ]) {
    test('FR-74: ${theme.brightness.name} tema Flutter bileşenlerine de renk verir', () {
      expect(theme.extension<AppColors>(), same(colors));
      expect(theme.colorScheme.primary, colors.primary);
      expect(theme.colorScheme.onPrimary, colors.onPrimary);
      expect(theme.colorScheme.surface, colors.surface);
      expect(theme.colorScheme.onSurface, colors.text);
      expect(theme.colorScheme.error, colors.danger);
      expect(theme.scaffoldBackgroundColor, colors.surface);
      expect(theme.iconTheme.size, 20);
    });

    testWidgets('FR-74: ${theme.brightness.name} temada varsayılan yazı', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: Text('Saha')),
        ),
      );

      final style = DefaultTextStyle.of(tester.element(find.text('Saha'))).style;
      expect(style.fontSize, 14);
      expect(style.height, 1.45);
      expect(style.letterSpacing, 0);
      expect(style.color, colors.text);
    });
  }
}
