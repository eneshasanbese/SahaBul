import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/session_user.dart';

import '../../support/form_tester.dart';
import '../../support/invitation_screen.dart';
import '../../support/test_app.dart';

/// Davetlinin girişe gidip dönmesi (FR-67).
void main() {
  late TestApp app;

  /// Oyuncunun e-postasıyla kodu doğrulatır; "Önce giriş yap" görünümü açılır.
  Future<void> openLoginRequired(WidgetTester tester) async {
    app = await startInvitation(tester);
    await tester.enter('E-posta', 'eski@example.com');
    await tester.enter('Parola', 'eskiparola1');
    await tester.openInvitation();
    await tester.verify(app.fakeApi, 'LOGIN', email: 'Player@example.com');
  }

  Future<void> logIn(WidgetTester tester, Visitor visitor, {String? email}) async {
    if (email != null) await tester.enter('E-posta', email);
    await tester.enter('Parola', 'parola12');
    app.fakeApi.reply(200, sessionJson(visitor));
    await tester.submit('Giriş yap');
  }

  Future<void> logOut(WidgetTester tester) async {
    await app.session.close();
    await tester.pumpAndSettle();
  }

  testWidgets('e-posta Girişte, kod girişten sonra dolu gelir; istek kendiliğinden gitmez', (
    tester,
  ) async {
    await openLoginRequired(tester);
    expect(tester.result, (
      LucideIcons.logIn,
      'Önce giriş yap',
      'Bu e-postayla oyuncu hesabın var. Giriş yapınca davete buradan devam edersin.',
    ));
    await tester.submit('Giriş yap');
    expect(app.location, AppRoutes.login);
    expect((tester.textOf('E-posta'), tester.textOf('Parola')), ('Player@example.com', ''));
    expect((tester.errorOf('E-posta'), tester.errorOf('Parola')), (null, null));

    app.fakeApi.requests.clear();
    await logIn(tester, Visitor.player);
    expect(app.location, AppRoutes.invitation);
    expect(tester.code, invitationCode);
    expect(find.text('1/2'), findsNothing);
    expect([for (final request in app.fakeApi.requests) '$request'], [loginPath]);

    // Kod bir kez dolar; altında oyuncunun ilk ekranı vardır.
    await app.back(tester);
    expect(app.location, AppRoutes.pitches);
    await app.push(tester, AppRoutes.invitation);
    expect(tester.code, isEmpty);
  });

  testWidgets('2. adımda oyuncu olduğu anlaşılan hesap da girişe gider', (tester) async {
    app = await startInvitation(tester);
    await tester.openInvitation();
    await tester.verify(app.fakeApi, 'REGISTER', email: 'player@example.com');
    await tester.enter('Telefon', '5550000001');
    await tester.enter('Parola', 'parola12');
    app.fakeApi.error('LOGIN_REQUIRED');
    await tester.submit(joinButton);
    expect(tester.result.$2, 'Önce giriş yap');
    await tester.submit('Giriş yap');
    await logIn(tester, Visitor.player);
    expect((app.location, tester.code), (AppRoutes.invitation, invitationCode));
  });

  testWidgets('girişteki eski hatalar kalkar', (tester) async {
    app = await startInvitation(tester);
    await tester.submit('Giriş yap');
    expect(tester.errorOf('E-posta'), isNotNull);
    await tester.openInvitation();
    await tester.verify(app.fakeApi, 'LOGIN', email: 'player@example.com');
    await tester.submit('Giriş yap');
    expect((tester.errorOf('E-posta'), tester.errorOf('Parola')), (null, null));
  });

  testWidgets('yanlış paroladan sonraki doğru girişte de davet sürer', (tester) async {
    await openLoginRequired(tester);
    await tester.submit('Giriş yap');
    await tester.enter('Parola', 'yanlis123');
    app.fakeApi.error('INVALID_CREDENTIALS');
    await tester.submit('Giriş yap');
    await logIn(tester, Visitor.player);
    expect((app.location, tester.code), (AppRoutes.invitation, invitationCode));
  });

  testWidgets('başka hesapla girilince ilk ekranı açılır, kod sonra da görünmez', (tester) async {
    await openLoginRequired(tester);
    await tester.submit('Giriş yap');
    await logIn(tester, Visitor.owner, email: 'owner@example.com');
    expect(app.location, AppRoutes.calendar);

    await logOut(tester);
    await logIn(tester, Visitor.player, email: 'player@example.com');
    expect(app.location, AppRoutes.pitches);
    await app.push(tester, AppRoutes.invitation);
    expect(tester.code, isEmpty);
  });

  testWidgets('başka yolla oturum açan hesap kodu göremez', (tester) async {
    await openLoginRequired(tester);
    await tester.submit('Giriş yap');
    // Kayıt, giriş formundan geçmeden oturum açar.
    final other = {...accountJson(Visitor.player), 'email': 'baska@example.com'};
    await app.session.open(TestApp.sessionToken, SessionUser.fromJson(other));
    await tester.pumpAndSettle();
    await app.push(tester, AppRoutes.invitation);
    expect(tester.code, isEmpty);
  });

  testWidgets('geri tuşuyla dönünce Girişte yazılanlar değişmez', (tester) async {
    await openLoginRequired(tester);
    await app.back(tester);
    expect(app.location, AppRoutes.login);
    expect(
      (tester.textOf('E-posta'), tester.textOf('Parola')),
      ('eski@example.com', 'eskiparola1'),
    );
    await logIn(tester, Visitor.player, email: 'player@example.com');
    expect(app.location, AppRoutes.pitches);
  });

  testWidgets('davet yokken girişin kendi dönüş adresi açılır', (tester) async {
    app = await startInvitation(tester);
    await app.go(tester, AppRoutes.pitches);
    await app.push(tester, AppRoutes.loginThen('/pitches/5'));
    await logIn(tester, Visitor.player, email: 'player@example.com');
    expect(app.location, '/pitches/5');
  });
}
