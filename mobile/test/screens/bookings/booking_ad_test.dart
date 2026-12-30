import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/row_card.dart';

import '../../support/ad_screens.dart';
import '../../support/booking_json.dart';
import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';

const _adRow = 'İlanım';

Map<String, dynamic> _withAd({String status = 'OPEN', int openCount = 2}) => playerBookingJson({
  'ad': {'id': 9, 'status': status, 'openCount': openCount},
  'adAllowed': false,
});

void main() {
  Finder infoText(String text) => find.text(text, findRichText: true);

  for (final (status, openCount, value) in const [
    ('OPEN', 2, 'Açık · 2 yer'),
    ('FULL', 0, 'Doldu'),
  ]) {
    testWidgets('FR-55: $status ilan "$value" yazar ve ilanı açar', (tester) async {
      final app = await openBooking(tester, _withAd(status: status, openCount: openCount));
      expect(tester.rows, ['Saha sayfası', 'Yol tarifi', _adRow, cancelRow]);
      expect(tester.widget<AppRow>(find.widgetWithText(AppRow, _adRow)).value, value);
      await tester.tapRow(_adRow);
      expect(app.location, '/ads/9');
    });
  }

  testWidgets('FR-48: ilan açılabiliyorsa İlan aç\'a götürür', (tester) async {
    final app = await openBooking(tester, playerBookingJson());
    expect(tester.rows, ['Saha sayfası', 'Yol tarifi', openAdRow, cancelRow]);
    await tester.tapRow(openAdRow);
    expect(app.location, '/bookings/40/new-ad');
  });

  testWidgets('ilan yoksa ve açılamıyorsa satır kartı da yoktur', (tester) async {
    await openBooking(tester, playerBookingJson({'adAllowed': false}));
    expect(tester.rows, ['Saha sayfası', 'Yol tarifi', cancelRow]);
    expect(find.byType(RowCard), findsNWidgets(2));
  });

  testWidgets('FR-55: ilanlı iptal penceresi ilanın kapanacağını yazar; sonra satır kalkar', (
    tester,
  ) async {
    final app = await openBooking(tester, _withAd());
    await tester.tapRow(cancelRow);
    expect(
      infoText(
        'Ücretin tamamı, 1.500 TL, kartına iade edilir. '
        'Açık ilanın kapanır; katılan oyunculara bildirim gider.',
      ),
      findsOneWidget,
    );
    app.fakeApi.reply(200, cancelledBookingJson(role: 'PLAYER'));
    await tester.submit(cancelButton);
    expect(tester.rows, ['Saha sayfası']);
  });

  testWidgets('ilansız iptal penceresinde ilan cümlesi yoktur', (tester) async {
    await openBooking(tester, playerBookingJson());
    await tester.tapRow(cancelRow);
    expect(infoText('Ücretin tamamı, 1.500 TL, kartına iade edilir.'), findsOneWidget);
  });
}
