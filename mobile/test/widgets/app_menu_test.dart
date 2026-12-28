import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/app_badge.dart';
import 'package:sahabul/widgets/app_menu.dart';

import '../support/test_app.dart';

/// docs/05, Alt menü: kişinin düğmeleri, sırasıyla.
const _menus = <Visitor, List<(String, IconData)>>{
  Visitor.guest: [('Sahalar', LucideIcons.mapPin), ('Giriş yap', LucideIcons.logIn)],
  Visitor.player: [
    ('Sahalar', LucideIcons.mapPin),
    ('Rezervasyon', LucideIcons.calendar),
    ('İlanlar', LucideIcons.users),
    ('Bildirimler', LucideIcons.bell),
    ('Hesabım', LucideIcons.user),
  ],
  Visitor.pendingOwner: [
    ('İşletmem', LucideIcons.store),
    ('Bildirimler', LucideIcons.bell),
    ('Hesabım', LucideIcons.user),
  ],
  Visitor.owner: [
    ('Takvim', LucideIcons.calendar),
    ('Sahalar', LucideIcons.landPlot),
    ('Raporlar', LucideIcons.chartColumn),
    ('Bildirimler', LucideIcons.bell),
    ('Hesabım', LucideIcons.user),
  ],
  Visitor.employee: [
    ('Takvim', LucideIcons.calendar),
    ('Sahalar', LucideIcons.landPlot),
    ('Bildirimler', LucideIcons.bell),
    ('Hesabım', LucideIcons.user),
  ],
  Visitor.admin: [
    ('İşletmeler', LucideIcons.store),
    ('Kullanıcılar', LucideIcons.users),
    ('Şikâyetler', LucideIcons.flag),
    ('Hesabım', LucideIcons.user),
  ],
};

final _menu = find.byType(AppMenu);

Finder _inMenu(Finder finder) => find.descendant(of: _menu, matching: finder);

void main() {
  Future<TestApp> openMenu(WidgetTester tester, Visitor visitor) async {
    final app = TestApp();
    await app.pump(tester);
    if (visitor == Visitor.guest) {
      await app.go(tester, AppRoutes.pitches);
    } else {
      await app.logIn(tester, visitor);
    }
    return app;
  }

  void setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  for (final MapEntry(key: visitor, value: buttons) in _menus.entries) {
    testWidgets('${visitor.name}: düğmeler, sıraları ve simgeleri', (tester) async {
      await openMenu(tester, visitor);

      final labels = tester.widgetList<Text>(_inMenu(find.byType(Text)));
      final icons = tester.widgetList<Icon>(_inMenu(find.byType(Icon)));
      expect([for (final label in labels) label.data], [for (final (label, _) in buttons) label]);
      expect([for (final icon in icons) icon.icon], [for (final (_, icon) in buttons) icon]);
    });
  }

  testWidgets('seçili düğme bağlantı, diğerleri soluk yazı rengindedir', (tester) async {
    final app = await openMenu(tester, Visitor.player);
    await app.go(tester, AppRoutes.bookings);

    final colors = tester.element(_menu).colors;
    for (final (index, icon) in tester.widgetList<Icon>(_inMenu(find.byType(Icon))).indexed) {
      expect(icon.size, 21);
      expect(icon.color, index == 1 ? colors.link : colors.textMuted);
    }
  });

  testWidgets('320 genişlikte ve 2 kat yazıda taşmaz, yüksekliği 62 kalır', (tester) async {
    setScreen(tester, const Size(320, 640), textScale: 2);
    await openMenu(tester, Visitor.player);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_menu), const Size(320, 62));
    final label = tester.widget<RichText>(
      find.descendant(of: _inMenu(find.text('Rezervasyon')), matching: find.byType(RichText)),
    );
    expect(label.textScaler, TextScaler.noScaling);
  });

  testWidgets('hareket çubuğunun payı 62 yüksekliğin altına eklenir', (tester) async {
    setScreen(tester, const Size(360, 720));
    tester.view.padding = const FakeViewPadding(bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    await openMenu(tester, Visitor.player);

    expect(tester.getSize(_menu).height, 62 + 24);
  });

  testWidgets('1000 genişlikte düğmeler ortadaki 600 içinde kalır', (tester) async {
    setScreen(tester, const Size(1000, 700));
    await openMenu(tester, Visitor.player);

    expect(tester.getSize(_menu).width, 1000);
    final buttons = _inMenu(find.byType(InkWell));
    expect(tester.getRect(buttons.first).left, 200);
    expect(tester.getRect(buttons.last).right, 800);
  });

  testWidgets('rozet sayıyı simgenin sağ üstünde gösterir, 0 iken görünmez', (tester) async {
    final app = await openMenu(tester, Visitor.player);
    expect(find.byType(AppBadge), findsNothing);

    app.badges.setCount(AppRoutes.notifications, 12);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBadge), matching: find.text('12')), findsOneWidget);
    final bell = tester.getTopLeft(_inMenu(find.byIcon(LucideIcons.bell)));
    expect(tester.getTopLeft(find.byType(AppBadge)), bell + const Offset(13, -5));

    app.badges.setCount(AppRoutes.notifications, 0);
    await tester.pumpAndSettle();
    expect(find.byType(AppBadge), findsNothing);
  });
}
