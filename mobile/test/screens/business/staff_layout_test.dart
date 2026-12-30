import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/icon_tap.dart';

import '../../support/booking_screens.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/staff_json.dart';
import '../../support/staff_screen.dart';

final _name = 'Abdurrahmangazi Karahisarlıoğulları'.padRight(50, 'ğ');
final _email = '${'uzun-e-posta-adresi-'.padRight(63, 'x')}@example.com';

/// Çalışanlar'ı ve pencerelerini uzun yazılarla açar. Taşma, Flutter'ın hatası olarak
/// testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            expect((_name.length, _email.length), (50, 75));
            final app = await startStaff(tester);
            setScreen(tester, size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            await app.theme.select(theme);
            await tester.pumpAndSettle();

            app.fakeApi.reply(200, staffJson());
            await app.push(tester, AppRoutes.employees);
            expect(find.text('Henüz çalışanın yok'), findsOneWidget);

            // Klavye açıkken form.
            await tester.submit(openInvite);
            tester.view.viewInsets = const FakeViewPadding(bottom: 200);
            await tester.pumpAndSettle();
            await tester.addPerson();
            await tester.submit(sendInvite);
            expect(tester.personError(2, 'E-posta'), 'Geçerli bir e-posta yaz.');
            tester.view.viewInsets = FakeViewPadding.zero;
            await tester.pumpAndSettle();
            await tester.ensureVisible(tester.fieldOf(countLabel));
            await tester.enter(countLabel, '2');
            for (final number in [1, 2]) {
              await tester.fillPerson(number, name: _name, email: '$number$_email');
            }
            app.fakeApi.error('INVITATION_NOT_SENT');
            await tester.submit(sendInvite);
            app.fakeApi.reply(
              201,
              staffJson(
                employees: [employeeJson(3, name: _name, email: _email)],
                invitations: [
                  invitationJson(7, {
                    'wantedCount': 10,
                    'acceptedCount': 10,
                    'expiresAt': '2027-01-03T11:31:00Z',
                    'recipients': [
                      recipientJson(11, _name, _email, 'LOCKED'),
                      recipientJson(12, _name, _email, 'NOT_SENT'),
                    ],
                  }),
                ],
              ),
            );
            await tester.submit(sendInvite);
            expect(stripText('1 kişiye kod gönderilemedi.'), findsOneWidget);
            await tester.pump(const Duration(seconds: 5));
            await tester.pumpAndSettle();

            await tester.tapAndSettle(find.byType(IconTap));
            app.fakeApi.offline();
            await tester.submit('Çıkar');
            app.fakeApi.offline();
            await app.back(tester);

            await tester.tapAndSettle(find.text('Kod kilitlendi'));
            await tester.tapRow(cancelInvitation);
            app.fakeApi.offline();
            await tester.submit(cancelInvitation);
            expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
          },
        );
      }
    }
  }
}
