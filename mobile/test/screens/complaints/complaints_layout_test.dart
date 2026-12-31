import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/buttons/complaint_flag.dart';
import 'package:sahabul/widgets/buttons/header_flag.dart';

import '../../support/ad_json.dart';
import '../../support/ad_screens.dart';
import '../../support/business_json.dart';
import '../../support/complaint_json.dart';
import '../../support/complaint_screens.dart';
import '../../support/form_tester.dart';
import '../../support/review_json.dart';
import '../../support/review_screens.dart' hide RequestLog;
import '../../support/screen.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

final _longName = 'Çok Uzun Adlı Kapalı Halı Saha ve Spor Tesisi '.padRight(97, 'ğ');
final _longText = 'Zemin çok iyiydi, yine geliriz. '.padRight(500, 'ş');
final _longDescription = 'Bu metin uygun değil. '.padRight(300, 'ş');

/// Şikâyetler'i, pencerelerini ve bayraklı iki ekranı uzun yazılarla açar. Taşma,
/// Flutter'ın hatası olarak testi kendiliğinden düşürür.
void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(1000, 700)]) {
    for (final textScale in [1.0, 2.0]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        final name = '${size.width} × ${size.height}, $textScale kat yazı, ${theme.name} tema';

        Future<void> prepare(WidgetTester tester, TestApp app) async {
          setScreen(tester, size, textScale: textScale);
          setSystemBars(tester, top: 24, bottom: 16);
          await app.theme.select(theme);
          await tester.pumpAndSettle();
        }

        testWidgets('FR-65: Şikâyetler $name taşma vermez', (tester) async {
          final app = await startComplaints(tester, size: size, textScale: textScale, badge: 120);
          await prepare(tester, app);
          await _list(tester, app);
          for (final detail in _longDetails) {
            await _sheets(tester, app, detail);
          }
        });

        testWidgets('FR-65: bayraklı yorumlar ve şikâyet penceresi $name taşma vermez', (
          tester,
        ) async {
          final app = await startReviews(tester);
          await prepare(tester, app);
          app.fakeApi.reply(
            200,
            pitchReviewsJson([_longReview], businessName: _longName, pitchName: _longName),
          );
          await app.push(tester, AppRoutes.pitchReviews(4));
          final flags = find.byType(ComplaintFlag);
          for (var i = 0; i < 40 && flags.evaluate().isEmpty; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, -100));
            await tester.pump();
          }
          await tester.tapFlag(flags.last);
          await _complain(tester, app, size.height);
        });

        testWidgets('FR-65: bayraklı ilan ve şikâyet penceresi $name taşma vermez', (tester) async {
          final app = await startAd(tester);
          await prepare(tester, app);
          app.fakeApi.reply(200, adDetailJson({'businessName': _longName}));
          await app.push(tester, AppRoutes.ad(9));
          await tester.tapFlag(find.byType(HeaderFlag));
          await _complain(tester, app, size.height);
          expect(tester.widget<HeaderFlag>(find.byType(HeaderFlag)).complained, isTrue);
        });
      }
    }
  }
}

final _longReview = reviewJson(12, {
  'authorName': _longName,
  'comment': _longText,
  'complainable': true,
  'replies': [
    replyJson(1, _longText, name: _longName, business: true, complainable: true),
    replyJson(2, _longText, name: _longName, complained: true),
  ],
});

const _counts = {'otherPendingCount': 12345, 'replyPendingCount': 12345};

final _longFields = {
  'reason': 'MISLEADING',
  'description': _longDescription,
  'reporterName': _longName,
  'businessName': _longName,
  'pitchName': _longName,
};

/// Üç türün en uzun ayrıntısı.
final _longDetails = [
  complaintDetailJson(1, {
    ..._longFields,
    ..._counts,
    'review': reviewJson(12, {'authorName': _longName, 'comment': _longText}),
  }),
  replyComplaintJson(1, {
    ..._longFields,
    'otherPendingCount': 12345,
    'review': reviewJson(12, {'authorName': _longName, 'comment': _longText}),
    'reply': replyJson(7, _longText, name: _longName, business: true),
  }),
  adComplaintJson(
    1,
    changes: {
      ..._longFields,
      'otherPendingCount': 12345,
      'ad': {
        'ownerName': _longName,
        'note': _longDescription,
        'card': adCardJson(9, {'businessName': _longName, 'pitchName': _longName}),
      },
    },
  ),
];

Map<String, dynamic> _longCard(int id, [Map<String, dynamic> changes = const {}]) =>
    complaintJson(id, {
      'reason': 'MISLEADING',
      'reporterName': _longName,
      'authorName': _longName,
      'text': _longText,
      'businessName': _longName,
      ...changes,
    });

Future<void> _list(WidgetTester tester, TestApp app) async {
  app.fakeApi.offline();
  await app.go(tester, AppRoutes.complaints);
  app.fakeApi.reply(
    200,
    pageJson([
      _longCard(1, {'result': 'CONTENT_REMOVED', 'resolvedAt': '2025-12-20T09:00:00Z'}),
      _longCard(2, {
        ...resolvedAs('REJECTED'),
        'type': 'AD',
        'text': null,
        'startsAt': '2025-12-26T19:00:00Z',
      }),
    ], totalItems: 12345678),
  );
  await tester.selectTab('Sonuçlanan');
  expect(tester.filterNote, '12.345.678 sonuçlanan şikâyet');
  await tester.drag(find.byType(ListView), const Offset(0, -3000));
  await tester.pumpAndSettle();

  app.fakeApi.reply(200, pageJson([]));
  await tester.openFilter();
  await tester.choose('Yorum');
  app.fakeApi.reply(200, pageJson([_longCard(1), _longCard(2)], totalItems: 12345678));
  await tester.selectTab('Bekleyen');
  expect(tester.filterNote, '12.345.678 şikâyet bulundu');
}

/// 1. şikâyeti açar, reddi ve kaldırmayı hatayla dener, sonra vazgeçer.
Future<void> _sheets(WidgetTester tester, TestApp app, Map<String, dynamic> detail) async {
  app.fakeApi.reply(200, detail);
  await tester.tapAt(tester.getTopLeft(tester.complaintCard(1)) + const Offset(20, 14));
  await tester.pumpAndSettle();
  final remove = switch (detail['type']) {
    'REVIEW' => 'Yorumu kaldır',
    'REPLY' => 'Cevabı kaldır',
    _ => 'İlanı kaldır',
  };
  for (final button in [rejectButton, remove]) {
    await tester.ensureVisible(tester.decision(button));
    await tester.pumpAndSettle();
    if (button == rejectButton) app.fakeApi.offline();
    await tester.tapDecision(button);
  }
  expect(tester.sheetTitle, endsWith('kaldırılsın mı?'));
  app.fakeApi.offline();
  await tester.submit(remove);
  app.fakeApi.reply(200, pageJson([_longCard(1), _longCard(2)], totalItems: 12345678));
  await app.back(tester);
  expect(tester.sheetOpen, isFalse);
}

/// Klavye açıkken uzun açıklama yazar; düğme klavyenin üstündedir. Önce hatayla, sonra
/// başarıyla gönderir.
Future<void> _complain(WidgetTester tester, TestApp app, double height) async {
  await tester.submit(complainButton);
  await tester.choose('Yanıltıcı bilgi');
  final visibleHeight = height * 0.55;
  tester.view.viewInsets = FakeViewPadding(bottom: height - visibleHeight);
  await tester.showKeyboard(find.byType(EditableText));
  await tester.pumpAndSettle();
  await tester.enter(complaintDescription, _longDescription);
  await tester.pumpAndSettle();
  expect(tester.getRect(tester.button(complainButton)).bottom, lessThanOrEqualTo(visibleHeight));
  app.fakeApi.offline();
  await tester.submit(complainButton);
  app.fakeApi.reply(204);
  await tester.submit(complainButton);
  tester.view.resetViewInsets();
  await tester.pumpAndSettle();
  expect(tester.sheetOpen, isFalse);
}
