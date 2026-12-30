import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/filled_icon.dart';
import 'package:sahabul/widgets/fields/star_picker.dart';
import 'package:sahabul/widgets/layout/form_body.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/test_app.dart';

void main() {
  const open = 'Değerlendir';
  const send = 'Gönder';
  const connectionLost = 'Bağlantı kurulamadı. Yeniden dene.';
  final sheet = find.byType(SheetFrame);
  final card = find.byType(ReviewCard);

  Finder inSheet(String text) => find.descendant(of: sheet, matching: find.text(text));

  Map<String, dynamic> reviewed({int rating = 4, String comment = 'Güzeldi'}) => pastBookingJson({
    'review': reviewJson(12, {
      'rating': rating,
      'comment': comment,
      'replies': [replyJson(7, 'Teşekkürler', name: 'Merkez Halı Saha', business: true)],
    }),
  });

  Future<TestApp> openSheet(WidgetTester tester) async {
    final app = await openBooking(tester, pastBookingJson({'reviewable': true}));
    await tester.submit(open);
    expect(sheet, findsOneWidget);
    return app;
  }

  /// Pencereyi puan ve yorumla doldurur.
  Future<TestApp> openFilled(WidgetTester tester) async {
    final app = await openSheet(tester);
    await tester.tapStar(4);
    await tester.enter('Yorumun', '  Güzeldi ');
    return app;
  }

  Future<void> close(WidgetTester tester, TestApp app) async {
    await app.back(tester);
    expect(sheet, findsNothing);
  }

  List<String> requests(TestApp app) => [for (final request in app.fakeApi.requests) '$request'];

  group('FR-45: ayrıntıdaki değerlendirme', () {
    testWidgets('hak varsa bilgi kutusu ve altta düğme vardır', (tester) async {
      await openBooking(tester, pastBookingJson({'reviewable': true}));
      expect(tester.status.$1, 'Oynandı');
      expect(
        tester.widget<InfoBox>(find.byType(InfoBox)).text,
        'Maç nasıldı? Puanın ve yorumun diğer oyunculara yol gösterir.',
      );
      expect(tester.widget<FormBody>(find.byType(FormBody)).bottom, isNotNull);
      expect(tester.button(open), findsOneWidget);
      expect(card, findsNothing);
    });

    testWidgets('değerlendirdiyse yorumu cevaplarıyla durur, "Cevap yaz" ve bayrak yoktur', (
      tester,
    ) async {
      await openBooking(tester, reviewed());
      expect(find.text('Değerlendirmen'), findsOneWidget);
      final review = tester.widget<ReviewCard>(card);
      expect((review.text, review.stars, review.date.day), ('Güzeldi', 4, 20));
      expect(find.text('Teşekkürler'), findsOneWidget);
      expect(review.onReply, isNull);
      expect(review.flag, isNull);
      expect(tester.button(open), findsNothing);
      expect(find.byType(InfoBox), findsNothing);
    });

    testWidgets('FR-63: yorumu kaldırıldıysa hiçbiri yoktur', (tester) async {
      await openBooking(tester, pastBookingJson());
      expect(tester.button(open), findsNothing);
      expect(find.byType(InfoBox), findsNothing);
      expect(find.text('Değerlendirmen'), findsNothing);
      expect(card, findsNothing);
    });

    for (final visitor in const [Visitor.owner, Visitor.employee, Visitor.admin]) {
      testWidgets('${visitor.name}: değerlendirme parçaları yoktur', (tester) async {
        await openBooking(
          tester,
          staffBookingJson({'started': true, 'ended': true, 'cancellable': false}),
          visitor: visitor,
        );
        expect(tester.button(open), findsNothing);
        expect(find.byType(InfoBox), findsNothing);
        expect(card, findsNothing);
      });
    }
  });

  group('FR-45: Değerlendir penceresi', () {
    testWidgets('maçı yazar; puan seçili gelmez ve değiştirilebilir', (tester) async {
      await openSheet(tester);
      expect(inSheet('Merkez Halı Saha · A Sahası, Pzt 28 Aralık'), findsOneWidget);
      expect(inSheet('Gönderdikten sonra değiştiremezsin.'), findsOneWidget);
      expect(inSheet('0/500'), findsOneWidget);
      expect(tester.starPicker.value, isNull);

      Set<Color> colors(Iterable<FilledIcon> stars) => {for (final star in stars) star.color};
      List<FilledIcon> stars() => [
        ...tester.widgetList<FilledIcon>(
          find.descendant(of: find.byType(StarPicker), matching: find.byType(FilledIcon)),
        ),
      ];
      final empty = colors(stars()).single;
      await tester.tapStar(4);
      expect(tester.starPicker.value, 4);
      expect(colors(stars().take(4)), isNot(contains(empty)));
      expect(stars().last.color, empty);
      await tester.tapStar(2);
      expect(tester.starPicker.value, 2);
      expect(colors(stars().skip(2)), {empty});
    });

    testWidgets('puan ve kırpılmış yorum gider; ekran cevapla değişir', (tester) async {
      final app = await openFilled(tester);
      final held = app.fakeApi.hold();
      await tester.submit(send, settle: false);
      expect(tester.isBusy(send), isTrue);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(10, 10));
      // İlk kare kapanmayı başlatırdı, ikincisi bitirirdi.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(sheet, findsOneWidget);

      held.reply(201, reviewed());
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(requests(app), ['POST $reviewPath']);
      expect(app.fakeApi.requests.single.body, {'rating': 4, 'comment': 'Güzeldi'});
      expect(card, findsOneWidget);
      expect(tester.button(open), findsNothing);
    });

    testWidgets('eksiklerin ikisi birden yazar; tamamlananın hatası kalkar', (tester) async {
      final app = await openSheet(tester);
      await tester.enter('Yorumun', '   ');
      await tester.submit(send);
      expect(tester.starPicker.error, 'Puan seç.');
      expect(inSheet('Puan seç.'), findsOneWidget);
      expect(tester.errorOf('Yorumun'), 'Yorumunu yaz.');

      await tester.tapStar(3);
      expect(tester.starPicker.error, isNull);
      expect(tester.errorOf('Yorumun'), 'Yorumunu yaz.');
      await tester.enter('Yorumun', 'İyi');
      await tester.pump();
      expect(tester.errorOf('Yorumun'), isNull);
      await close(tester, app);
      expect(app.fakeApi.requests, isEmpty);
    });

    testWidgets('backend\'in alan hataları kendi yerinde yazar', (tester) async {
      final app = await openFilled(tester);
      app.fakeApi.error(
        'VALIDATION_FAILED',
        status: 400,
        fields: {'rating': 'Puan uygunsuz.', 'comment': 'Yorum uygunsuz.'},
      );
      await tester.submit(send);
      expect(tester.starPicker.error, 'Puan uygunsuz.');
      expect(tester.errorOf('Yorumun'), 'Yorum uygunsuz.');
      expect(tester.widget<SheetFrame>(sheet).error, isNull);
    });

    testWidgets('zaten değerlendirildiyse pencere yazısız kapanır, yorum görünür', (tester) async {
      final app = await openFilled(tester);
      app.fakeApi
        ..error('ALREADY_REVIEWED', status: 409)
        ..reply(200, reviewed(comment: 'Önceki'));
      await tester.submit(send);
      expect(sheet, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(requests(app), ['POST $reviewPath', 'GET $bookingPath']);
      expect(tester.widget<ReviewCard>(card).text, 'Önceki');
    });

    testWidgets('son hâli okunamazsa pencere açık kalır ve o hata yazar', (tester) async {
      final app = await openFilled(tester);
      app.fakeApi
        ..error('ALREADY_REVIEWED', status: 409)
        ..offline();
      await tester.submit(send);
      expect(inSheet(connectionLost), findsOneWidget);
    });

    testWidgets('sunucu hatasında puan ve yorum kalır, yeniden gönderilir', (tester) async {
      final app = await openFilled(tester);
      app.fakeApi.reply(500);
      await tester.submit(send);
      expect(inSheet('Bir sorun oluştu. Yeniden dene.'), findsOneWidget);
      expect(tester.starPicker.value, 4);
      expect(tester.textOf('Yorumun'), '  Güzeldi ');

      app.fakeApi.reply(201, reviewed());
      await tester.submit(send);
      expect(card, findsOneWidget);
      // Yazıldığı için ayrıca yenilenmez.
      expect(requests(app), ['POST $reviewPath', 'POST $reviewPath']);
    });

    testWidgets('hatadan sonra kapatılırsa ekran yenilenir', (tester) async {
      final app = await openFilled(tester);
      app.fakeApi.offline();
      await tester.submit(send);
      app.fakeApi.reply(200, reviewed());
      await close(tester, app);
      expect(requests(app).last, 'GET $bookingPath');
      expect(card, findsOneWidget);
    });
  });
}
