import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/review_screens.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(140, 'ğ');
final _longText = 'Zemin çok iyiydi, yine geliriz. '.padRight(500, 'ş');

final _longReview = reviewJson(12, {
  'authorName': _longName,
  'comment': _longText,
  'replies': [
    replyJson(1, _longText, name: _longName, business: true),
    replyJson(2, _longText, name: _longName),
  ],
});

/// Yorumları, iki pencereyi ve değişen iki ekranı uzun yazılarla açar. Taşma,
/// Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final name = '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema';
        final visibleHeight = size.height * 0.55;

        Future<void> prepare(WidgetTester tester, TestApp app) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();
        }

        /// Klavye açıkken [label] alanına uzun yazı yazar; yazılan satır ve düğme
        /// klavyenin üstünde kalır.
        Future<void> typeLong(WidgetTester tester, String label) async {
          tester.view.viewInsets = FakeViewPadding(bottom: size.height - visibleHeight);
          await tester.showKeyboard(find.byType(EditableText));
          await tester.pumpAndSettle();
          await tester.enter(label, _longText);
          await tester.pumpAndSettle();
          final field = tester.state<EditableTextState>(find.byType(EditableText));
          final render = field.renderEditable;
          final caret = render.getLocalRectForCaret(field.textEditingValue.selection.extent);
          final caretBottom = render.localToGlobal(caret.bottomLeft).dy;
          expect(caretBottom, lessThanOrEqualTo(visibleHeight));
          expect(tester.getRect(tester.button('Gönder')).bottom, lessThanOrEqualTo(visibleHeight));
        }

        testWidgets('FR-65: yorumlar ve cevap penceresi $name taşma vermez', (tester) async {
          final app = await startReviews(tester, visitor: Visitor.owner);
          await prepare(tester, app);
          app.fakeApi.reply(
            200,
            pitchReviewsJson(
              [_longReview],
              count: 12345678,
              businessName: _longName,
              pitchName: _longName,
            ),
          );
          await app.push(tester, AppRoutes.pitchReviews(4));
          for (var i = 0; i < 30 && find.text('Cevap yaz').evaluate().isEmpty; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, -200));
            await tester.pump();
          }
          await tester.tapReply(_longText);
          await typeLong(tester, 'Cevabın');
          app.fakeApi.offline();
          await tester.submit('Gönder');
          expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
          app.fakeApi.reply(201, _longReview);
          await tester.submit('Gönder');
          expect(find.byType(SheetFrame), findsNothing);
        });

        testWidgets('FR-65: değerlendirme $name taşma vermez', (tester) async {
          final app = await startBookings(tester);
          await prepare(tester, app);
          final longBooking = {'businessName': _longName, 'pitchName': _longName};
          app.fakeApi.reply(200, pageJson([]));
          await app.go(tester, AppRoutes.bookings);
          app.fakeApi.reply(
            200,
            pageJson([
              bookingCardJson(1, {...longBooking, 'reviewable': true}),
              bookingCardJson(2, {...longBooking, 'rating': 5}),
            ]),
          );
          await tester.tap(find.text('Geçmiş'));
          await tester.pumpAndSettle();
          expect(find.byType(BookingCard), findsWidgets);

          app.fakeApi.reply(200, pastBookingJson({...longBooking, 'reviewable': true}));
          await app.push(tester, AppRoutes.booking(40));
          await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
          await tester.pumpAndSettle();
          await tester.submit('Değerlendir');
          await tester.submit('Gönder');
          expect(find.text('Puan seç.'), findsOneWidget);
          await tester.ensureVisible(find.bySemanticsLabel('5 puan'));
          await tester.pumpAndSettle();
          await tester.tapStar(5);
          await typeLong(tester, 'Yorumun');
          app.fakeApi.reply(500);
          await tester.submit('Gönder');
          app.fakeApi.reply(201, pastBookingJson({...longBooking, 'review': _longReview}));
          await tester.submit('Gönder');
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(find.byType(SheetFrame), findsNothing);
          expect(app.fakeApi.requests.last.body, {'rating': 5, 'comment': _longText});
          expect(find.byType(ReviewCard), findsOneWidget);
        });
      }
    }
  }
}
