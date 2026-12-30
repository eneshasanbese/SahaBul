import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/body_text.dart';

import 'fake_api.dart';
import 'form_tester.dart';
import 'screen.dart';
import 'test_app.dart';

const verifyPath = 'POST /api/invitations/verify';
const acceptPath = 'POST /api/invitations/accept';
const acceptAsPlayerPath = 'POST /api/invitations/accept-as-player';
const loginPath = 'POST /api/auth/login';
const invitedEmail = 'calisan@example.com';
const invitationCode = '012345';
const joinButton = 'Çalışan olarak katıl';

/// Yalnız Giriş ve Daveti kabul et gerçektir.
final invitationScreens = {
  for (final path in [AppRoutes.login, AppRoutes.invitation]) path: screenBuilders[path]!,
};

/// Giriş açıktır.
Future<TestApp> startInvitation(
  WidgetTester tester, {
  Size size = const Size(360, 740),
  Map<String, String> stored = const {},
}) async {
  setScreen(tester, size);
  final app = TestApp(screens: invitationScreens, stored: stored);
  await app.pump(tester);
  return app;
}

/// Daveti kabul et'i oyuncuyla açar, isteklerin kaydını boşaltır.
Future<TestApp> openAsPlayer(WidgetTester tester) async {
  final app = await startInvitation(tester);
  await app.logIn(tester, Visitor.player);
  await app.go(tester, AppRoutes.account);
  await app.push(tester, AppRoutes.invitation);
  app.fakeApi.requests.clear();
  return app;
}

/// Backend'in `INVITATION_BLOCKED` cevabı.
Map<String, dynamic> blockedJson(List<Map<String, dynamic>> blockers) => {
  'status': 409,
  'code': 'INVITATION_BLOCKED',
  'blockers': blockers,
};

Map<String, dynamic> blockerJson(
  String type, {
  String business = 'Merkez Halı Saha',
  String pitch = 'A Sahası',
  String startsAt = '2026-12-26T18:00:00Z',
}) => {'type': type, 'businessName': business, 'pitchName': pitch, 'startsAt': startsAt};

extension InvitationTester on WidgetTester {
  /// Giriş'teki "Davet kodum var".
  Future<void> openInvitation() async {
    await tap(find.text('Davet kodum var'));
    await pumpAndSettle();
  }

  /// Kodu doğrulatır; backend [nextStep] cevabını verir.
  Future<void> verify(FakeApi api, String nextStep, {String email = invitedEmail}) async {
    await enter('E-posta', email);
    await enterCode(invitationCode);
    api.reply(200, {'nextStep': nextStep});
    await submit('Devam et');
  }

  /// Şeritteki "Yeniden dene"; şerit ana düğmenin üstünü örter.
  Future<void> retry() async {
    await tap(find.text('Yeniden dene'));
    await pumpAndSettle();
  }

  /// Açık olan sonuç görünümünün simgesi, başlığı ve açıklaması.
  (IconData?, String, String) get result {
    final view = widget<StatusView>(find.byType(StatusView));
    return (view.icon, view.title, view.text);
  }

  List<String> get descriptions => [
    for (final text in widgetList<BodyText>(find.byType(BodyText))) text.text,
  ];

  /// Engelleyen kayıtlar: simge, tür ve açıklama.
  List<(IconData, String, String)> get records => [
    for (final row in widgetList<RecordRow>(find.byType(RecordRow)))
      (row.icon, row.title, row.description),
  ];
}
