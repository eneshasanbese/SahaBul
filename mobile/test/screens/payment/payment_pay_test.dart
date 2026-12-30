import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/core/theme/app_theme.dart';
import 'package:sahabul/models/payment_card.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/password_field.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/form_tester.dart';
import '../../support/payment_screen.dart';
import '../../support/pitch_page_screen.dart';
import '../../support/test_app.dart';

const _notTaken = 'Ödeme alınmadı.';

void main() {
  testWidgets('FR-35: istek doğru biçimdedir; sürerken form ve geri tuşu çalışmaz', (tester) async {
    final app = await openPayment(tester, hold: {'nonRefundable': true});
    await tester.fillCard();
    await tester.tap(find.byType(CheckRow));
    final paying = app.fakeApi.hold();
    await tester.tapPay();

    expect('${app.fakeApi.requests.single}', 'POST $payPath');
    expect(app.fakeApi.requests.single.body, {
      'requestId': app.fakeApi.paymentIds.single,
      'cardHolder': 'Örnek Oyuncu',
      'cardNumber': '4111111111111111',
      'expiry': '12/30',
      'cvv': '123',
      'nonRefundableAccepted': true,
    });
    expect(tester.isBusy(pay), isTrue);
    final fields = tester.widgetList<AppField>(find.byType(AppField));
    expect(fields.map((field) => field.enabled), everyElement(isFalse));
    expect(tester.widget<PasswordField>(find.byType(PasswordField)).enabled, isFalse);

    expect(tester.back, HeaderBack.passive);
    final icon = tester.widget<Icon>(find.byIcon(LucideIcons.chevronLeft));
    expect(icon.color, AppTheme.light.extension<AppColors>()!.hint);
    final backArea = find.ancestor(
      of: find.byIcon(LucideIcons.chevronLeft),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(backArea).onTap, isNull);
    await tester.tap(backArea);
    await tester.binding.handlePopRoute();
    await tester.tap(find.byType(CheckRow));
    await tester.tap(find.bySemanticsLabel('Göster'));
    await tester.tap(tester.button(pay));
    await tester.tapOnText(find.textRange.ofSubstring('Test kartları'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.sheet, isNull);
    expect(find.bySemanticsLabel('Göster'), findsOneWidget);
    expect(tester.widget<CheckRow>(find.byType(CheckRow)).value, isTrue);
    expect(app.location, paymentLocation);
    expect(app.fakeApi.requests, hasLength(1));

    paying.reply(200, declinedJson('CARD_DECLINED'));
    await tester.pumpAndSettle();
    expect(tester.isBusy(pay), isFalse);
    expect(tester.back, HeaderBack.normal);
  });

  test('FR-39: kart bilgisi yazdırılmaz', () {
    const card = PaymentCard(
      holder: 'Örnek',
      number: '4111',
      expiry: '12/30',
      cvv: '123',
      nonRefundableAccepted: false,
    );
    for (final value in [card.holder, card.number, card.expiry, card.cvv]) {
      expect('$card', isNot(contains(value)));
    }
  });

  group('FR-36: ödeme alınınca', () {
    Future<TestApp> paid(WidgetTester tester) async {
      final app = await openPayment(tester);
      await tester.fillCard();
      app.fakeApi.reply(200, succeededJson);
      await tester.submit(pay);
      return app;
    }

    testWidgets('kesinleştiği yazar, geri tuşu işlemez', (tester) async {
      final app = await paid(tester);
      final view = tester.widget<StatusView>(find.byType(StatusView));
      expect(view.icon, LucideIcons.check);
      expect(view.title, 'Rezervasyonun kesinleşti');
      expect(view.text, 'Merkez Halı Saha · A Sahası\nCmt 26 Aralık, 21:00–22:00');
      expect((view.button!.label, view.link!.text), ('Rezervasyonu gör', 'Sahalara dön'));
      expect(tester.back, HeaderBack.none);
      expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
      expect(find.byType(SelectionBar), findsNothing);

      await app.back(tester);
      expect(app.location, paymentLocation);
      expect(tester.sheet, isNull);
      await tester.pump(const Duration(minutes: 6));
      expect(tester.result, 'Rezervasyonun kesinleşti');
    });

    testWidgets('"Rezervasyonu gör" ayrıntıyı açar, geri basınca saha sayfası gelir', (
      tester,
    ) async {
      final app = await paid(tester);
      await tester.submit('Rezervasyonu gör');
      expect(app.location, paidLocation);
      app.fakeApi.reply(200, daySlotsJson());
      await app.back(tester);
      expect(app.location, '/pitches/4');
    });

    testWidgets('"Sahalara dön" aramayı açar', (tester) async {
      final app = await paid(tester);
      await tester.tapOnText(find.textRange.ofSubstring('Sahalara dön'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.pitches);
      expect(app.canPop, isFalse);
    });
  });

  testWidgets('FR-37: ret nedeni numaranın altındadır, alanlar dolu kalır, her deneme yenidir', (
    tester,
  ) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    for (final (reason, text) in const [
      ('INSUFFICIENT_FUNDS', 'Bakiye yetersiz. Başka bir kartla dene.'),
      ('CARD_DECLINED', 'Kart reddedildi. Başka bir kartla dene.'),
      ('NOT_TEST_CARD', 'Bu kart test kartı değil. Test kartlarından birini kullan.'),
      ('YENI_NEDEN', 'Kart reddedildi. Başka bir kartla dene.'),
    ]) {
      app.fakeApi.reply(200, declinedJson(reason));
      await tester.submit(pay);
      expect(tester.errorOf('Kart numarası'), text);
      expect(tester.textOf('Kart üzerindeki isim'), ' Örnek Oyuncu ');
      expect(tester.textOf('Kart numarası'), '4111 1111 1111 1111');
      expect((tester.textOf('Son kullanma'), tester.textOf('CVV')), ('12/30', '123'));
      expect(find.byType(SnackBar), findsNothing);
    }
    expect(app.fakeApi.paymentIds.toSet(), hasLength(4));
  });

  testWidgets('HOLD_EXPIRED "Süre doldu"yu açar', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    app.fakeApi.error('HOLD_EXPIRED', status: 409);
    await tester.submit(pay);
    expect(tester.result, 'Süre doldu');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('BOOKING_ALREADY_PAID kesinleştiğini gösterir', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    app.fakeApi.error('BOOKING_ALREADY_PAID', status: 409);
    await tester.submit(pay);
    expect(tester.result, 'Rezervasyonun kesinleşti');
  });

  testWidgets('VALIDATION_FAILED alanlarda yazar', (tester) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    app.fakeApi.error(
      'VALIDATION_FAILED',
      status: 400,
      fields: {'expiry': 'Son kullanma tarihi geçmiş.', 'requestId': 'Kimlik eksik.'},
    );
    await tester.submit(pay);
    expect(tester.errorOf('Son kullanma'), '');
    expect(find.text('Son kullanma tarihi geçmiş.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (name, code, fields) in const [
    ('tanınmayan kod', 'CONFLICT', <String, String>{}),
    ('formda olmayan alan', 'VALIDATION_FAILED', {'requestId': 'Kimlik eksik.'}),
  ]) {
    testWidgets('$name: "Ödeme alınmadı." şeridi çubuğun üstündedir, yeniden öder', (tester) async {
      final app = await openPayment(tester);
      await tester.fillCard();
      app.fakeApi.error(code, status: 409, fields: fields);
      await tester.submit(pay);
      expect(tester.result, isNull);
      expect(stripText(_notTaken), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(SnackBar)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(SelectionBar)).dy),
      );

      app.fakeApi.reply(200, succeededJson);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.paymentIds.toSet(), hasLength(2));
      expect(tester.result, 'Rezervasyonun kesinleşti');
    });
  }

  testWidgets('FR-35: ödeme sürerken şeritteki "Yeniden dene" ikinci ödeme göndermez', (
    tester,
  ) async {
    final app = await openPayment(tester);
    await tester.fillCard();
    app.fakeApi.error('CONFLICT', status: 409);
    await tester.submit(pay);
    final paying = app.fakeApi.hold();
    await tester.tapPay();
    await tester.tap(find.text('Yeniden dene'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(app.fakeApi.paymentIds, hasLength(2));
    paying.reply(200, succeededJson);
    await tester.pumpAndSettle();
    expect(tester.result, 'Rezervasyonun kesinleşti');
  });

  testWidgets('FR-29: onay ödeme anında gerekirse kutu görünen yere gelir', (tester) async {
    final app = await openPayment(tester, size: const Size(320, 480));
    await tester.fillCard();
    app.fakeApi.error('NON_REFUNDABLE_NOT_ACCEPTED');
    await tester.submit(pay);

    final row = find.byType(CheckRow);
    expect(tester.widget<CheckRow>(row).value, isFalse);
    expect(tester.widget<CheckRow>(row).error, isNull);
    expect(
      tester.getBottomLeft(row).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(SelectionBar)).dy),
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(app.fakeApi.requests.single.body, containsPair('nonRefundableAccepted', false));

    app.fakeApi.requests.clear();
    await tester.submit(pay);
    expect(app.fakeApi.requests, isEmpty);
    expect(find.text('Ödemek için bu kutuyu işaretle.'), findsOneWidget);

    await tester.tap(row);
    app.fakeApi.reply(200, succeededJson);
    await tester.submit(pay);
    expect(app.fakeApi.requests.single.body, containsPair('nonRefundableAccepted', true));
    expect(tester.result, 'Rezervasyonun kesinleşti');
  });

  group('FR-28: süre', () {
    testWidgets('her saniye azalır; bitince "Süre doldu" görünür, dönünce saatler yenilenir', (
      tester,
    ) async {
      final app = await openPayment(tester);
      await tester.pump(const Duration(seconds: 28));
      expect(tester.timeLeft, 'Kalan süre 4:32');
      await tester.pump(const Duration(seconds: 270));
      expect(tester.result, isNull);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.result, 'Süre doldu');
      final view = tester.widget<StatusView>(find.byType(StatusView));
      expect(view.icon, LucideIcons.timerOff);
      expect(view.text, 'Ayırdığın saat boşaldı. Hâlâ boşsa yeniden seçebilirsin.');
      expect(tester.back, HeaderBack.normal);

      app.fakeApi.reply(200, daySlotsJson());
      await tester.submit('Saha sayfasına dön');
      expect(app.location, '/pitches/4');
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath']);
    });

    testWidgets('dolunca geri simgesi ve geri tuşu onay sormadan döner', (tester) async {
      final app = await openPayment(tester);
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      app.fakeApi.reply(200, daySlotsJson());
      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/4');
    });

    testWidgets('kısa süre kalmışsa o kadar gösterilir', (tester) async {
      await openPayment(tester, hold: {'remainingSeconds': 45});
      expect(tester.timeLeft, 'Kalan süre 0:45');
    });

    testWidgets('maç başlasa da form kalır ve ödenir', (tester) async {
      final app = await openPayment(
        tester,
        hold: {'startsAt': '2026-12-26T11:32:00Z', 'nonRefundable': true},
      );
      await tester.pump(const Duration(minutes: 3));
      expect(tester.result, isNull);
      await tester.fillCard();
      await tester.tap(find.byType(CheckRow));
      app.fakeApi.reply(200, succeededJson);
      await tester.submit(pay);
      expect(tester.result, 'Rezervasyonun kesinleşti');
    });

    for (final (name, status, body, result) in [
      ('başarı', 200, succeededJson, 'Rezervasyonun kesinleşti'),
      ('ret', 200, declinedJson('CARD_DECLINED'), 'Süre doldu'),
      ('diğer hata', 409, {'status': 409, 'code': 'CONFLICT'}, 'Süre doldu'),
    ]) {
      testWidgets('ödeme sürerken biterse sonuç beklenir: $name', (tester) async {
        final app = await openPayment(tester);
        await tester.fillCard();
        final paying = app.fakeApi.hold();
        await tester.tapPay();
        await tester.pump(const Duration(minutes: 6));
        expect(tester.result, isNull);
        expect(tester.isBusy(pay), isTrue);
        paying.reply(status, body);
        await tester.pumpAndSettle();
        expect(tester.result, result);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('dolduktan sonra şeritteki "Yeniden dene" ödeme göndermez', (tester) async {
      final app = await openPayment(tester);
      await tester.fillCard();
      await tester.pump(const Duration(minutes: 4, seconds: 57));
      app.fakeApi.error('CONFLICT', status: 409);
      await tester.tap(tester.button(pay));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(stripText(_notTaken), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.result, 'Süre doldu');
      await tester.tap(find.text('Yeniden dene'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(app.fakeApi.paymentIds, hasLength(1));
    });
  });
}
