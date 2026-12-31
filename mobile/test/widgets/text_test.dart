import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/buttons/secondary_button.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/app_link.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/body_text.dart';
import 'package:sahabul/widgets/text/centered_line.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/main_header.dart';
import 'package:sahabul/widgets/text/step_line.dart';
import 'package:sahabul/widgets/text/text_link.dart';

import '../support/screen.dart';

void main() {
  testWidgets('başlığın zemini durum çubuğunun arkasına uzar, yazısı altında kalır', (
    tester,
  ) async {
    setScreen(tester, const Size(360, 640));
    setSystemBars(tester, top: 24);
    for (final (header, height) in [
      (const MainHeader('Sahalar'), 20 + 22 * 1.45 + 12),
      (const InnerHeader('Kayıt'), 54.0),
    ]) {
      await pumpComponent(tester, header);
      expect(tester.getTopLeft(find.byWidget(header)), Offset.zero);
      expect(
        tester.getSize(find.byWidget(header)).height,
        moreOrLessEquals(24 + height, epsilon: 1),
      );
    }
  });

  testWidgets('başlığın sağdaki bağlantısı sığmazsa altına geçer', (tester) async {
    for (final (textScale, below) in [(1.0, false), (2.0, true)]) {
      setScreen(tester, const Size(320, 640), textScale: textScale);
      await pumpComponent(
        tester,
        MainHeader('Bildirimler', action: AppLink('Tümünü okundu say', () {})),
      );
      final title = tester.getRect(find.text('Bildirimler'));
      final link = tester.getRect(find.byType(AppLink));
      if (below) {
        expect(link.top, greaterThanOrEqualTo(title.bottom));
        expect(link.left, 18);
      } else {
        expect(link.right, 320 - 18);
        expect(link.center.dy, moreOrLessEquals(title.center.dy, epsilon: 1));
      }
    }
  });

  testWidgets('geri simgesi verilen işi yapar, verilmezse önceki ekrana döner', (tester) async {
    var backs = 0;
    await pumpComponent(tester, InnerHeader('Kayıt', onBack: () => backs++));
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    expect(backs, 1);

    await pumpComponent(tester, const Text('önceki'));
    Navigator.of(tester.element(find.text('önceki')))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: InnerHeader('Kayıt'))));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('önceki'), findsOneWidget);
  });

  testWidgets('ilerleme çizgisinde biten ve süren adım ana düğme rengindedir', (tester) async {
    setScreen(tester, const Size(360, 640));
    await pumpComponent(tester, const StepLine(3, 2));

    final colors = tester.element(find.byType(StepLine)).colors;
    final bars = tester.widgetList<DecoratedBox>(
      find.descendant(of: find.byType(Expanded), matching: find.byType(DecoratedBox)),
    );
    expect(
      [for (final bar in bars) (bar.decoration as BoxDecoration).color],
      [colors.primary, colors.primary, colors.border],
    );
  });

  testWidgets('sekmeye dokununca sırası bildirilir', (tester) async {
    final selected = <int>[];
    await pumpComponent(tester, AppTabs(const ['Yaklaşan', 'Geçmiş'], 0, selected.add));

    await tester.tap(find.text('Geçmiş'));

    expect(selected, [1]);
    final colors = tester.element(find.byType(AppTabs)).colors;
    expect(tester.widget<Text>(find.text('Yaklaşan')).style!.color, colors.link);
    expect(tester.widget<Text>(find.text('Geçmiş')).style!.color, colors.textMuted);
  });

  testWidgets('"**" arasındaki yazı 600, diğeri normal kalınlıktadır', (tester) async {
    await pumpComponent(tester, const BodyText('**Gerekçe:** adres eksik'));

    final text = tester.widget<RichText>(find.byType(RichText));
    final weights = <String, FontWeight?>{};
    text.text.visitChildren((span) {
      if (span is TextSpan && (span.text ?? '').isNotEmpty) {
        weights[span.text!] = span.style?.fontWeight;
      }
      return true;
    });
    expect(weights, {'Gerekçe:': FontWeight.w600, ' adres eksik': null});
  });

  testWidgets('bağlantı dokununca çalışır, işlevi yoksa pasif renktedir', (tester) async {
    var taps = 0;
    await pumpComponent(tester, AppLink('Kayıt ol', () => taps++));
    await tester.tap(find.text('Kayıt ol'));
    expect(taps, 1);

    await pumpComponent(tester, const AppLink('Kayıt ol', null));
    final colors = tester.element(find.text('Kayıt ol')).colors;
    expect(tester.widget<Text>(find.text('Kayıt ol')).style!.color, colors.hint);
  });

  testWidgets('ortalı satırın yalnız bağlantısına dokunulur', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      CenteredLine(text: 'Hesabın yok mu?', link: TextLink('Kayıt ol', () => taps++)),
    );

    await tester.tapOnText(find.textRange.ofSubstring('yok mu?'));
    expect(taps, 0);
    await tester.tapOnText(find.textRange.ofSubstring('Kayıt ol'));
    expect(taps, 1);
  });

  testWidgets('ana düğme istek sürerken dokunulmaz, yazısının yerinde işaret döner', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(tester, PrimaryButton('Kaydet', () => taps++));
    expect(tester.getSize(find.byType(PrimaryButton)).height, 48);
    await tester.tap(find.text('Kaydet'));
    expect(taps, 1);

    await pumpComponent(tester, PrimaryButton('Kaydet', () => taps++, busy: true));
    expect(find.text('Kaydet'), findsNothing);
    expect(tester.getSize(find.byType(SmallSpinner)), const Size.square(20));
    await tester.tap(find.byType(PrimaryButton));
    expect(taps, 1);
    expect(tester.getSize(find.byType(PrimaryButton)).height, 48);
  });

  testWidgets('pasif ikincil düğmenin yazısı ipucu rengindedir', (tester) async {
    await pumpComponent(tester, const SecondaryButton('Kabul et', null));
    final colors = tester.element(find.text('Kabul et')).colors;
    expect(tester.widget<Text>(find.text('Kabul et')).style!.color, colors.hint);
  });
}
