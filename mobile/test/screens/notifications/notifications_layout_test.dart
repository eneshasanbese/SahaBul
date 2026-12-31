import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/app_badge.dart';

import '../../support/form_tester.dart';
import '../../support/notification_screen.dart';
import '../../support/screen.dart';

final _longBody =
    '${'Çok Uzun Adlı İşletme'.padRight(97, 'ğ')} · ${'Kapalı Saha'.padRight(97, 'ğ')}, '
    'Cmt 26 Ara, 21:00';

/// Taşma, Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 568), Size(360, 740), Size(740, 360), Size(1000, 800)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'FR-65: ${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema '
          'taşma vermez',
          (tester) async {
            final app = await startNotifications(tester, size: size, textScale: textScale);
            setSystemBars(tester, top: 24, bottom: 16);
            await app.theme.select(theme);
            app.fakeApi.answerInOrder('GET', notificationsPath);
            final answer = app.fakeApi.hold();
            await app.go(tester, AppRoutes.notifications);
            expect(tester.showsSkeleton, isTrue);
            answer.offline();
            await tester.pumpAndSettle();

            app.fakeApi.answerNotifications([
              for (var id = 9; id > 0; id--)
                notificationJson(id, {
                  'type': 'PARTICIPANT_LEFT',
                  'title': 'Bir oyuncu maçtan vazgeçti',
                  'body': _longBody,
                  'read': id.isEven,
                  'createdAt': '2025-12-0${id}T12:00:00Z',
                }),
            ], unread: 1204);
            await tester.ensureVisible(tester.button('Yeniden dene'));
            await tester.pumpAndSettle();
            await tester.submit('Yeniden dene');
            await app.reopen(tester);
            expect(find.widgetWithText(AppBadge, '1204'), findsOneWidget);
            expect(find.text(readAllLink).hitTestable(), findsOneWidget);
            await tester.scrollUntilVisible(tester.card(1), 300);
            await tester.pumpAndSettle();

            app.fakeApi.answerNotifications([]);
            await app.reopen(tester);
            expect(find.text('Henüz bildirimin yok', skipOffstage: false), findsOneWidget);
          },
        );
      }
    }
  }
}
