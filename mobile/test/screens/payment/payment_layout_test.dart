import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/field_box.dart';
import 'package:sahabul/widgets/fields/labeled_field.dart';
import 'package:sahabul/widgets/layout/pinned_top.dart';

import '../../support/form_tester.dart';
import '../../support/payment_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');

/// Klavyenin kapladığı yükseklik.
const _keyboard = 260.0;

/// Ödeme'yi, pencerelerini ve sonuçlarını uzun adla açar. Taşma, Flutter'ın hatası
/// olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('FR-65: Ödeme ${size.width} × ${size.height}, $textScale kat yazı, '
            '${theme.name} tema taşma vermez', (tester) async {
          final app = await openPayment(
            tester,
            hold: {
              'businessName': _longName,
              'pitchName': _longName,
              'districtName': _longName,
              'price': 99999999.5,
              'nonRefundable': true,
            },
          );
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();

          await tester.submit(pay);
          await _typeWithKeyboard(tester, size);
          await _sheets(tester, app);
          await _results(tester, app);
        });
      }
    }
  }
}

/// Yazılan alan klavyenin ve test uyarısının arkasında kalmaz.
Future<void> _typeWithKeyboard(WidgetTester tester, Size size) async {
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  for (final label in ['Kart üzerindeki isim', 'Kart numarası', 'Son kullanma', 'CVV']) {
    final box = find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(LabeledField)),
      matching: find.byType(FieldBox),
    );
    await tester.showKeyboard(find.descendant(of: box, matching: find.byType(EditableText)));
    await tester.pumpAndSettle();
    final rect = tester.getRect(box);
    expect(rect.bottom, lessThanOrEqualTo(size.height - _keyboard), reason: label);
    final form = find.descendant(of: find.byType(PinnedTop), matching: find.byType(Expanded)).first;
    expect(rect.top, greaterThanOrEqualTo(tester.getRect(form).top), reason: label);
    expect(find.byType(InfoBox), findsWidgets);
  }
  tester.view.resetViewInsets();
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _sheets(WidgetTester tester, TestApp app) async {
  final top = find.ancestor(
    of: find.byType(InfoBox).first,
    matching: find.byType(SingleChildScrollView),
  );
  await tester.drag(top, const Offset(0, -300));
  await tester.pumpAndSettle();
  await tester.tapOnText(find.textRange.ofSubstring('Test kartları'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('4111 1111 1111 1111'));
  await tester.pumpAndSettle();
  expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');

  await app.back(tester);
  app.fakeApi.offline();
  await tester.submit('Saati bırak');
  await app.back(tester);
  expect(tester.sheet, isNull);
}

Future<void> _results(WidgetTester tester, TestApp app) async {
  await tester.fillCard();
  // Odaktaki alan sayfayı kendine geri kaydırmasın.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(CheckRow));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(CheckRow));
  await tester.pump();
  for (var i = 0; i < 12; i++) {
    app.fakeApi.offline();
  }
  await tester.tapPay();
  expect(tester.result, 'Ödemenin sonucunu soruyoruz');
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(seconds: 3));
  }
  await tester.pump();
  expect(tester.result, 'Ödemenin sonucu öğrenilemedi');
  await tester.ensureVisible(tester.button('Yeniden sor'));
  app.fakeApi.reply(200, succeededJson);
  await tester.submit('Yeniden sor');
  expect(tester.result, 'Rezervasyonun kesinleşti');
}
