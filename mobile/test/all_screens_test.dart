import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/screens/placeholder_screen.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';

import 'support/all_api.dart';
import 'support/screen.dart';
import 'support/search_screen.dart' show resetTime, setTime;
import 'support/test_app.dart';

const _retry = 'Yeniden dene';
const _contentWidth = 600;

/// Ekran boyutu, telefonun yazı boyutu ayarı ve tema.
const _displays = [
  (Size(320, 568), 1.0, Brightness.light),
  (Size(320, 568), 2.0, Brightness.dark),
  (Size(360, 740), 1.0, Brightness.dark),
  (Size(412, 915), 2.0, Brightness.light),
  (Size(600, 960), 1.0, Brightness.light),
  (Size(1280, 800), 2.0, Brightness.dark),
];

/// Bütün ekranlar, açık oldukları herkesle ve her durumda (FR-64, FR-65).
void main() {
  test('24 ekranın 27 adresi de gerçek ekran açar', () {
    expect(
      {for (final screen in AppScreen.values) screen.number},
      {for (var number = 1; number <= 24; number++) number},
    );
    expect([for (final screen in AppScreen.values) screen.path], hasLength(27));
    expect(screenBuilders.keys.toSet(), {for (final screen in AppScreen.values) screen.path});
  });

  for (final screen in AppScreen.values) {
    for (final visitor in screen.visitors) {
      group('${screen.number} ${screen.path} ${visitor.name}', () => _testScreen(screen, visitor));
    }
  }
}

void _testScreen(AppScreen screen, Visitor visitor) {
  testWidgets('veri gelir', (tester) async {
    final (app, _) = await _open(tester, screen, visitor);

    expect(app.location, _locationOf(screen));
    expect(find.byType(PlaceholderScreen), findsNothing);
    expect(find.text(_retry), findsNothing);
  });

  if (_loadsOnOpen(screen)) {
    testWidgets('yüklenirken iskelet durur', (tester) async {
      final (app, api) = await _open(tester, screen, visitor, mode: ApiMode.pending);
      expect(app.location, _locationOf(screen));
      expect(find.byType(SkeletonBox), findsWidgets);
      expect(find.text(_retry), findsNothing);

      api.release();
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(find.text(_retry), findsNothing);
    });

    for (final (mode, title) in const [
      (ApiMode.serverError, 'Bir sorun oluştu'),
      (ApiMode.offline, 'Bağlantı kurulamadı'),
    ]) {
      testWidgets('"$title", yeniden deneyince veri gelir', (tester) async {
        final (app, api) = await _open(tester, screen, visitor, mode: mode);
        expect(app.location, _locationOf(screen));
        expect(find.text(title), findsOneWidget);

        api.mode = ApiMode.data;
        await tester.tap(find.text(_retry));
        await tester.pumpAndSettle();
        expect(find.text(title), findsNothing);
        expect(find.text(_retry), findsNothing);
        expect(find.byType(SkeletonBox), findsNothing);
      });
    }
  }

  if (_emptyTitle(screen, visitor) case final title?) {
    testWidgets('boşken "$title"', (tester) async {
      await _open(tester, screen, visitor, mode: ApiMode.empty);

      expect(find.text(title), findsOneWidget);
      expect(find.text(_retry), findsNothing);
    });
  }

  for (final (size, textScale, brightness) in _displays) {
    final name = '${size.width.toInt()}×${size.height.toInt()}, yazı $textScale';
    testWidgets('$name, ${brightness.name}', (tester) async {
      await _open(
        tester,
        screen,
        visitor,
        size: size,
        textScale: textScale,
        brightness: brightness,
      );
      await _scrollToEnd(tester, onStep: () => _expectCentered(tester, size.width));
    });
  }
}

/// Açılırken veri isteyen ekran mı; diğerlerinde yükleniyor ve hata durumu yoktur.
bool _loadsOnOpen(AppScreen screen) =>
    !const {1, 2, 3, 4, 5, 10, 15}.contains(screen.number) && screen.path != AppRoutes.newPitch;

/// docs/05'teki boş görünümün başlığı; ekranın boş görünümü yoksa `null`.
String? _emptyTitle(AppScreen screen, Visitor visitor) => switch (screen.number) {
  6 => 'Henüz bildirimin yok',
  7 => 'Uygun saha bulunamadı',
  9 => 'Henüz yorum yok',
  11 => 'Gelecek rezervasyonun yok',
  13 => 'Şu an açık ilan yok',
  17 => visitor == Visitor.owner ? 'Henüz sahan yok' : 'Henüz saha yok',
  18 => visitor == Visitor.owner ? 'Henüz sahan yok' : 'Henüz saha yok',
  20 => 'Henüz çalışanın yok',
  21 => 'Henüz sahan yok',
  22 => 'Bekleyen başvuru yok',
  23 => 'Henüz kullanıcı yok',
  24 => 'Bekleyen şikâyet yok',
  _ => null,
};

String _locationOf(AppScreen screen) => screen.path
    .replaceAll(r'(\d+)', '')
    .replaceAll(':pitchId', '$pitchId')
    .replaceAll(':bookingId', '$bookingId')
    .replaceAll(':adId', '$adId')
    .replaceAll(':businessId', '$businessId');

/// Ekranı [visitor]'ın gerçek ekranlarının üstünde açar. Bugün 26 Aralık 2026 cumartesi,
/// saat 14.30'dur.
Future<(TestApp, AllApi)> _open(
  WidgetTester tester,
  AppScreen screen,
  Visitor visitor, {
  ApiMode mode = ApiMode.data,
  Size size = const Size(360, 740),
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  setScreen(tester, size, textScale: textScale);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  setTime(14, 30);
  addTearDown(resetTime);

  final api = AllApi(visitor);
  final app = TestApp(screens: screenBuilders, badges: badgeSources, fakeApi: api);
  await app.pump(tester);

  // Rolün ilk ekranı oturumla birlikte istek gönderir; onun kipi oturumdan önce seçilir.
  final location = _locationOf(screen);
  final opensWithSession = visitor.home == location;
  if (opensWithSession) api.mode = mode;
  if (visitor != Visitor.guest) {
    await app.session.open(TestApp.sessionToken, sessionUserOf(visitor));
    await _settle(tester, api.mode);
  }
  if (opensWithSession) return (app, api);

  api.mode = mode;
  if (screen.inMenu) {
    app.router.router.go(location);
  } else {
    app.router.router.push(location, extra: extraOf(screen));
  }
  await _settle(tester, mode);
  return (app, api);
}

/// Bekleyen istekte dönen işaret hiç durmaz.
Future<void> _settle(WidgetTester tester, ApiMode mode) async {
  if (mode != ApiMode.pending) {
    await tester.pumpAndSettle();
    return;
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// Dikey kayan her alanı yarım ekranlık adımlarla sonuna götürür; taşan parça çizilince
/// test kendiliğinden düşer.
Future<void> _scrollToEnd(WidgetTester tester, {required VoidCallback onStep}) async {
  onStep();
  final vertical = find.byWidgetPredicate(
    (widget) => widget is Scrollable && axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
  );
  for (final area in tester.stateList<ScrollableState>(vertical).toList()) {
    while (area.mounted && area.position.extentAfter > 0) {
      final position = area.position;
      final next = position.pixels + position.viewportDimension / 2;
      position.jumpTo(next.clamp(0, position.maxScrollExtent));
      await tester.pumpAndSettle();
      onStep();
    }
  }
}

/// Yazılar ve simgeler ortadaki 600'ün dışına çıkmaz; yana kayan içerik sayılmaz.
void _expectCentered(WidgetTester tester, double width) {
  if (width <= _contentWidth) return;
  final left = (width - _contentWidth) / 2;
  final content = find.byWidgetPredicate((widget) => widget is RichText || widget is SvgPicture);
  final visible = content.hitTestable().evaluate().toList();
  expect(visible, isNotEmpty);
  for (final element in visible) {
    if (Scrollable.maybeOf(element, axis: Axis.horizontal) != null) continue;
    final box = element.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final reason = '${element.widget.toStringShort()} $rect';
    expect(rect.left, greaterThanOrEqualTo(left), reason: reason);
    expect(rect.right, lessThanOrEqualTo(left + _contentWidth), reason: reason);
  }
}
