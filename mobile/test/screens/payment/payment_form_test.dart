import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/password_field.dart';
import 'package:sahabul/widgets/payment/test_card_row.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/section_title.dart';

import '../../support/form_tester.dart';
import '../../support/payment_screen.dart';
import '../../support/pitch_page_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

String? _pairError(WidgetTester tester) => tester.widget<FieldPair>(find.byType(FieldPair)).error;

void main() {
  testWidgets('bütün parçalar sırasıyla ve yazılarıyla çizilir', (tester) async {
    await openPayment(tester);

    expect(tester.widget<InnerHeader>(find.byType(InnerHeader)).title, 'Ödeme');
    expect(tester.back, HeaderBack.normal);
    final warning = tester.widget<InfoBox>(find.byType(InfoBox));
    expect(warning.text, '**Test ortamıdır, gerçek kart girmeyin.**');
    expect((warning.icon, warning.link!.text), (LucideIcons.triangleAlert, 'Test kartları'));

    final card = tester.widget<BookingCard>(find.byType(BookingCard));
    expect(card.startsAt, DateTime.utc(2026, 12, 26, 21));
    expect(card.businessName, 'Merkez Halı Saha');
    expect(card.pitchLine, 'A Sahası · Kadıköy');
    expect(card.price, 1800);
    expect(find.text('Kart bilgileri'), findsOneWidget);

    final fields = tester.widgetList<AppField>(find.byType(AppField)).toList();
    final cvv = tester.widget<PasswordField>(find.byType(PasswordField));
    expect(
      [for (final field in fields) (field.label, field.hint, field.keyboard)],
      const [
        ('Kart üzerindeki isim', null, null),
        ('Kart numarası', '0000 0000 0000 0000', TextInputType.number),
        ('Son kullanma', 'AA/YY', TextInputType.number),
      ],
    );
    expect((cvv.label, cvv.hint, cvv.keyboard), ('CVV', '3 hane', TextInputType.number));
    // FR-39: telefon kart bilgisini doldurmaz ve kaydetmez.
    expect(fields.every((field) => field.secret) && cvv.secret, isTrue);
    expect(find.byType(CheckRow), findsNothing);

    expect(tester.timeLeft, 'Kalan süre 5:00');
    expect(tester.widget<SelectionBar>(find.byType(SelectionBar)).price, '1.800 TL');
    expect(tester.button(pay), findsOneWidget);

    final tops = [
      find.byType(InnerHeader),
      find.byType(InfoBox),
      find.byType(BookingCard),
      find.byType(SectionTitle),
      find.byWidget(fields[0]),
      find.byWidget(fields[1]),
      find.byType(FieldPair),
      find.byType(SelectionBar),
    ].map((part) => tester.getTopLeft(part).dy).toList();
    expect(tops, [...tops]..sort());
  });

  testWidgets('FR-29: maça 3 saatten az kaldıysa uyarı ve işaretsiz onay kutusu vardır', (
    tester,
  ) async {
    await openPayment(tester, hold: {'nonRefundable': true});
    final note = tester.widget<InfoBox>(find.byType(InfoBox).last);
    expect(note.text, '**Maça 3 saatten az kaldı.** Bu rezervasyon iptal ve iade edilemez.');
    final row = tester.widget<CheckRow>(find.byType(CheckRow));
    expect((row.text, row.value), ('İptal ve iade edilemeyeceğini anladım.', false));
    expect(
      tester.getTopLeft(find.byType(CheckRow)).dy,
      greaterThan(tester.getBottomLeft(find.byType(InfoBox).last).dy),
    );
  });

  testWidgets('FR-40: form kayınca başlık, test uyarısı ve çubuk yerinde kalır', (tester) async {
    await openPayment(tester, size: const Size(360, 480), hold: {'nonRefundable': true});
    final parts = [find.byType(InnerHeader), find.byType(InfoBox).first, find.byType(SelectionBar)];
    final before = [for (final part in parts) tester.getRect(part)];
    final card = tester.getTopLeft(find.byType(BookingCard)).dy;
    await tester.drag(find.byType(BookingCard), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(BookingCard)).dy, lessThan(card - 100));
    expect([for (final part in parts) tester.getRect(part)], before);
  });

  testWidgets('FR-32, FR-33: hatalar birlikte çıkar, istek gitmez; değişenin hatası kalkar', (
    tester,
  ) async {
    final app = await openPayment(tester, hold: {'nonRefundable': true});
    await tester.submit(pay);

    expect(app.fakeApi.requests, isEmpty);
    expect(tester.errorOf('Kart üzerindeki isim'), 'Kart üzerindeki ismi yaz.');
    expect(tester.errorOf('Kart numarası'), 'Kart numarası geçersiz.');
    expect((tester.errorOf('Son kullanma'), tester.errorOf('CVV')), ('', ''));
    expect(_pairError(tester), 'Son kullanma tarihini AA/YY olarak yaz.\nCVV 3 hane olmalı.');
    CheckRow row() => tester.widget<CheckRow>(find.byType(CheckRow));
    expect(row().error, 'Ödemek için bu kutuyu işaretle.');

    await tester.enter('Kart üzerindeki isim', 'Örnek');
    await tester.pump();
    expect(tester.errorOf('Kart üzerindeki isim'), isNull);
    expect(tester.errorOf('Kart numarası'), isNotNull);
    await tester.enter('Kart numarası', '4');
    await tester.enter('Son kullanma', '1');
    await tester.pump();
    expect(tester.errorOf('Kart numarası'), isNull);
    expect(tester.errorOf('Son kullanma'), isNull);
    expect(_pairError(tester), 'CVV 3 hane olmalı.');
    await tester.enter('CVV', '1');
    await tester.tap(find.byType(CheckRow));
    await tester.pump();
    expect(tester.errorOf('CVV'), isNull);
    expect((row().error, row().value), (null, true));
  });

  testWidgets('FR-33: rakamlar gruplanır, geçmiş tarih kendi yazısını gösterir', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard(expiry: '1126');
    expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');
    expect(tester.textOf('Son kullanma'), '11/26');
    await tester.enter('CVV', '12345');
    expect(tester.textOf('CVV'), '123');
    await tester.submit(pay);
    expect(_pairError(tester), 'Son kullanma tarihi geçmiş.');
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('kısa ekranda hatalı ilk alan görünen yere kayar', (tester) async {
    await openPayment(tester, size: const Size(360, 480), hold: {'nonRefundable': true});
    await tester.fillCard();
    await tester.submit(pay);
    final error = find.text('Ödemek için bu kutuyu işaretle.');
    expect(
      tester.getBottomLeft(error).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(SelectionBar)).dy),
    );
    await tester.enter('Kart üzerindeki isim', '');
    await tester.submit(pay);
    expect(
      tester.getTopLeft(find.text('Kart üzerindeki isim')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(InfoBox).first).dy),
    );
  });

  testWidgets('FR-40: test kartına dokununca numara yazılır, hatası kalkar, pencere kapanır', (
    tester,
  ) async {
    final app = await openPayment(tester);
    await tester.submit(pay);
    for (final (number, result) in const [
      ('4111 1111 1111 1111', 'Ödeme başarılı'),
      ('4000 0000 0000 9995', 'Bakiye yetersiz'),
      ('4000 0000 0000 0002', 'Kart reddedildi'),
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring('Test kartları'));
      await tester.pumpAndSettle();
      expect(tester.sheet, 'Test kartları');
      expect(
        find.text(
          'Birine dokununca numarası kart alanına yazılır. Son kullanma için geçmemiş bir '
          'tarih, CVV için 3 hane yaz.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TestCardRow), findsNWidgets(3));
      final row = find.widgetWithText(TestCardRow, number);
      expect(find.descendant(of: row, matching: find.text(result)), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.sheet, isNull);
      expect(tester.textOf('Kart numarası'), number);
      expect(tester.errorOf('Kart numarası'), isNull);
    }
    expect(tester.errorOf('Kart üzerindeki isim'), isNotNull);
    expect(app.location, paymentLocation);
  });

  testWidgets('test kartı seçilmeden kapatılan pencere numarayı değiştirmez', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard(number: '4000');
    await tester.tapOnText(find.textRange.ofSubstring('Test kartları'));
    await tester.pumpAndSettle();
    await app.back(tester);
    expect(tester.sheet, isNull);
    expect(tester.textOf('Kart numarası'), '4000');
    expect(app.location, paymentLocation);
  });

  testWidgets('form kaydırılınca klavye kapanır', (tester) async {
    await openPayment(tester, size: const Size(360, 480));
    await tester.showKeyboard(find.byType(EditableText).first);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.drag(find.byType(SectionTitle), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('ayırma bilgisi olmadan açılan adres Saha arama\'ya geçer', (tester) async {
    setScreen(tester, const Size(360, 640));
    final app = pitchPageApp(screens: paymentScreens);
    await app.pump(tester);
    await app.logIn(tester, Visitor.player);
    await app.push(tester, paymentLocation);
    expect(app.location, AppRoutes.pitches);
    expect(app.canPop, isFalse);
    expect(app.fakeApi.requests, isEmpty);
  });

  testWidgets('hesap ve tema değişince form ve süre kalır', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    await tester.pump(const Duration(seconds: 28));
    await app.theme.select(ThemeMode.dark);
    app.session.updateUser(sessionUserOf(Visitor.player));
    await tester.pumpAndSettle();
    expect(app.location, paymentLocation);
    expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');
    expect(tester.timeLeft, 'Kalan süre 4:32');
  });
}
