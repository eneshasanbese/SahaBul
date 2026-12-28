import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/providers/theme_provider.dart';

import '../support/broken_storage.dart';
import '../support/test_app.dart';

void main() {
  void expectTheme(WidgetTester tester, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final context = tester.element(find.text('Giriş'));
    expect(Theme.of(context).brightness, brightness);
    expect(context.colors, same(dark ? AppColors.dark : AppColors.light));
    // Durum çubuğunun simgeleri zeminin tersidir.
    expect(
      SystemChrome.latestStyle!.statusBarIconBrightness,
      dark ? Brightness.light : Brightness.dark,
    );
  }

  void setPhoneTheme(WidgetTester tester, Brightness brightness) {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  testWidgets('FR-74: kayıt yoksa telefonun teması izlenir', (tester) async {
    final app = TestApp();
    await app.theme.load();
    expect(app.theme.mode, ThemeMode.system);
    await app.pump(tester);
    expectTheme(tester, Brightness.light);

    setPhoneTheme(tester, Brightness.dark);
    await tester.pumpAndSettle();
    expectTheme(tester, Brightness.dark);
  });

  testWidgets('FR-74: seçilen tema hemen uygulanır, telefonunkini izlemez', (tester) async {
    final app = TestApp();
    await app.pump(tester);

    await app.theme.select(ThemeMode.dark);
    await tester.pump();
    expectTheme(tester, Brightness.dark);

    setPhoneTheme(tester, Brightness.dark);
    await app.theme.select(ThemeMode.light);
    await tester.pump();
    expectTheme(tester, Brightness.light);
  });

  testWidgets('FR-74: seçim çıkıştan sonra ve yeniden açılışta geçerlidir', (tester) async {
    final app = TestApp();
    await app.pump(tester);

    for (final mode in ThemeMode.values) {
      await app.theme.select(mode);
      await app.logIn(tester, Visitor.player);
      await app.session.close();
      await tester.pumpAndSettle();
      expect(app.theme.mode, mode);

      final reopened = ThemeProvider(app.store);
      await reopened.load();
      expect(reopened.mode, mode);
    }
  });

  test('FR-74: tanınmayan kayıt telefon ayarı sayılır', () async {
    final app = TestApp(stored: {'theme_mode': 'mavi'});
    await app.theme.load();
    expect(app.theme.mode, ThemeMode.system);
  });

  test('FR-74: depo hata verirse telefon ayarıyla açılır, seçim yine uygulanır', () async {
    final app = TestApp();
    breakSecureStorage();

    await app.theme.load();
    expect(app.theme.mode, ThemeMode.system);
    await app.theme.select(ThemeMode.dark);
    expect(app.theme.mode, ThemeMode.dark);
  });
}
