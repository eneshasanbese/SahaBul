import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/slot_hold.dart';
import 'package:sahabul/screens/account/login_screen.dart';
import 'package:sahabul/screens/account/register_screen.dart';
import 'package:sahabul/widgets/bars/bottom_panel.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/text/centered_line.dart';

import '../../support/pitch_page_screen.dart';
import '../../support/test_app.dart';

const _taken = 'Bu saat az önce doldu. Başka bir saat seç.';
const _notBookable = 'Bu saat artık seçilemez. Başka bir saat seç.';

void main() {
  group('FR-28: ayırma', () {
    testWidgets('istek sürerken saat, gün, düğme ve geri tuşu çalışmaz', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      final holding = app.fakeApi.hold();
      await tester.tapReserve(settle: false);
      await tester.pump();

      expect(app.fakeApi.requests.single.toString(), 'POST $holdPath');
      expect(app.fakeApi.requests.single.body, {'pitchId': 4, 'startsAt': '2026-12-26T18:00:00Z'});
      expect(tester.reserving, isTrue);

      await tester.tap(tester.hourBox('22:00'));
      await tester.pump();
      expect(tester.selectedHour, '21:00');
      await tester.tap(tester.hourBox('21:00'));
      await tester.tapDay(28, settle: false);
      await tester.tap(find.byType(PrimaryButton));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.bySemanticsLabel('Geri'));
      await tester.pump(const Duration(seconds: 1));
      expect(app.location, '/pitches/4');
      expect(app.fakeApi.requests, hasLength(1));
      expect(tester.selectedHour, '21:00');
      expect(tester.days.selected, DateTime.utc(2026, 12, 26));

      holding.offline();
      await tester.pumpAndSettle();
      expect(tester.reserving, isFalse);
      await app.back(tester);
      expect(app.location, AppRoutes.pitches);
    });

    testWidgets('başarıda ödeme açılır; dönünce saatler yenilenir, gün kalır, seçim kalkar', (
      tester,
    ) async {
      Object? extra;
      final app = await openPitchPage(
        tester,
        screens: {
          r'/bookings/:bookingId(\d+)/payment': (_, GoRouterState state) {
            extra = state.extra;
            return const Scaffold(body: Text('Ödeme'));
          },
        },
      );
      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await tester.tapDay(28);
      await tester.tapHour('21:00');
      app.fakeApi.reply(201, holdJson);
      await tester.tapReserve();

      expect(app.location, '/bookings/40/payment');
      expect(
        extra,
        isA<SlotHold>()
            .having((hold) => hold.id, 'id', 40)
            .having((hold) => hold.businessName, 'businessName', 'Merkez Halı Saha')
            .having((hold) => hold.pitchName, 'pitchName', 'A Sahası')
            .having((hold) => hold.districtName, 'districtName', 'Kadıköy')
            .having((hold) => hold.startsAt, 'startsAt', DateTime.utc(2026, 12, 26, 18))
            .having((hold) => hold.price, 'price', 1800)
            .having((hold) => hold.nonRefundable, 'nonRefundable', isFalse)
            .having((hold) => hold.expiresAt, 'expiresAt', DateTime.utc(2026, 12, 26, 11, 35)),
      );

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await app.back(tester);
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath 2026-12-28']);
      expect(tester.days.selected, DateTime.utc(2026, 12, 28));
      expect(tester.selectedHour, isNull);
      expect(find.byType(BottomPanel), findsNothing);
    });

    for (final (code, text) in const [
      ('SLOT_TAKEN', _taken),
      ('SLOT_NOT_BOOKABLE', _notBookable),
    ]) {
      testWidgets('FR-27: $code yazısı çubuktadır, saat hemen dolar ve saatler yenilenir', (
        tester,
      ) async {
        final app = await openPitchPage(tester);
        await tester.tapHour('21:00');
        app.fakeApi.error(code, status: 409);
        final refreshed = app.fakeApi.hold();
        await tester.tapReserve();

        expect(app.fakeApi.log, ['POST $holdPath', 'GET $slotsPath']);
        expect(tester.bar, [text]);
        expect(tester.hours, ['×20:00', '×21:00', '22:00', '23:00']);
        expect(tester.selectedHour, isNull);
        expect(find.byType(SnackBar), findsNothing);

        refreshed.reply(200, daySlotsJson(slots: [slotJson(26, 22), slotJson(26, 23)]));
        await tester.pumpAndSettle();
        expect(tester.hours, ['22:00', '23:00']);
        expect(tester.bar, [text]);

        await tester.tapHour('22:00');
        expect(tester.bar, ['Cmt 26 Aralık · 22:00–23:00', '1.800 TL', reserve]);
      });
    }

    testWidgets('FR-27: saatler yenilenemese de saat dolu görünür; gün değişince yazı kalkar', (
      tester,
    ) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi
        ..error('SLOT_TAKEN', status: 409)
        ..offline();
      await tester.tapReserve();
      expect(tester.hours, ['×20:00', '×21:00', '22:00', '23:00']);
      expect(tester.bar, [_taken]);

      app.fakeApi.reply(200, daySlotsJson(day: 28));
      await tester.tapDay(28);
      expect(find.byType(BottomPanel), findsNothing);
    });

    for (final (text, offline) in const [
      ('Bağlantı kurulamadı.', true),
      ('Bir sorun oluştu.', false),
    ]) {
      testWidgets('"$text" şeridi çubuğun üstündedir, seçim kalır, yeniden denenir', (
        tester,
      ) async {
        final app = await openPitchPage(tester);
        await tester.tapHour('21:00');
        // CONFLICT: iki telefondan aynı anda ayırma.
        offline ? app.fakeApi.offline() : app.fakeApi.error('CONFLICT', status: 409);
        await tester.tapReserve();

        expect(find.text(text), findsOneWidget);
        expect(tester.selectedHour, '21:00');
        expect(
          tester.getBottomLeft(find.byType(SnackBar)).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(BottomPanel)).dy),
        );

        app.fakeApi.requests.clear();
        await tester.tapHour('22:00');
        app.fakeApi.reply(201, holdJson);
        await tester.tap(find.text('Yeniden dene'));
        await tester.pumpAndSettle();
        expect(app.fakeApi.requests.first.body, {'pitchId': 4, 'startsAt': '2026-12-26T19:00:00Z'});
        expect(app.location, '/bookings/40/payment');
      });
    }

    testWidgets('ayırma sürerken şeritteki "Yeniden dene" ikinci istek göndermez', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi.offline();
      await tester.tapReserve();
      final holding = app.fakeApi.hold();
      await tester.tapReserve(settle: false);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(app.fakeApi.log, ['POST $holdPath', 'POST $holdPath']);
      holding.reply(201, holdJson);
      await tester.pumpAndSettle();
      expect(app.location, '/bookings/40/payment');
    });

    testWidgets('sürerken öne gelinirse saatler istenmez, seçim kalır', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      final holding = app.fakeApi.hold();
      await tester.tapReserve(settle: false);
      for (final state in const [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(const Duration(seconds: 1));
      expect(app.fakeApi.log, ['POST $holdPath']);
      expect(tester.selectedHour, '21:00');
      holding.offline();
      await tester.pumpAndSettle();
    });

    testWidgets('ayırmadan önce başlamış yenilemenin cevabı seçimi düşürmez', (tester) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      final refreshed = app.fakeApi.hold();
      await app.reopen(tester);
      final holding = app.fakeApi.hold();
      await tester.tapReserve(settle: false);
      refreshed.reply(200, daySlotsJson(slots: [slotJson(26, 21, available: false)]));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.reserving, isTrue);
      expect(tester.selectedHour, '21:00');
      holding.offline();
      await tester.pumpAndSettle();
    });

    testWidgets('cevabı kaybolan ayırmadan sonra saat dolu görünse de yeniden denenir', (
      tester,
    ) async {
      final app = await openPitchPage(tester);
      await tester.tapHour('21:00');
      app.fakeApi
        ..offline()
        ..reply(200, daySlotsJson(slots: [slotJson(26, 21, available: false)]));
      await tester.tapReserve();
      await app.reopen(tester);
      expect(tester.selectedHour, isNull);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(201, holdJson);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.requests.first.body, {'pitchId': 4, 'startsAt': '2026-12-26T18:00:00Z'});
      expect(app.location, '/bookings/40/payment');
    });
  });

  group('FR-09: girişsiz', () {
    const returnTo = '/pitches/4?date=2026-12-27&hour=0';
    final night = daySlotsJson(day: 27, slots: [slotJson(27, 0)]);

    Future<TestApp> openSheet(WidgetTester tester) async {
      final app = await openPitchPage(
        tester,
        visitor: Visitor.guest,
        screens: {
          AppRoutes.login: (_, state) =>
              LoginScreen(returnTo: state.uri.queryParameters['returnTo']),
          AppRoutes.register: (_, state) =>
              RegisterScreen(returnTo: state.uri.queryParameters['returnTo']),
        },
      );
      app.fakeApi.reply(200, night);
      await tester.tapDay(27);
      await tester.tapHour('00:00');
      app.fakeApi.requests.clear();
      await tester.tapReserve();
      return app;
    }

    Finder inSheet(Finder finder) => find.descendant(of: find.byType(SheetFrame), matching: finder);

    testWidgets('"Saati ayır" pencere açar, saat istenmez; vazgeçince seçim kalır', (tester) async {
      final app = await openSheet(tester);
      expect(tester.widget<SheetFrame>(find.byType(SheetFrame)).title, 'Giriş yap');
      expect(
        inSheet(find.text('Saati ayırmak için giriş yapmalısın.', findRichText: true)),
        findsOneWidget,
      );
      expect(app.fakeApi.log, isEmpty);

      await app.back(tester);
      expect(find.byType(SheetFrame), findsNothing);
      expect(app.location, '/pitches/4');
      expect(tester.selectedHour, '00:00');
    });

    testWidgets('girişten sonra aynı gün ve saat seçilidir, geri Saha arama\'yı açar', (
      tester,
    ) async {
      final app = await openSheet(tester);
      await tester.tap(inSheet(find.byType(PrimaryButton)));
      await tester.pumpAndSettle();
      final login = tester.widget<LoginScreen>(find.byType(LoginScreen));
      expect(login.returnTo, returnTo);

      app.fakeApi.reply(200, night);
      await app.logIn(tester, Visitor.player, returnTo: login.returnTo);
      expect(app.location, returnTo);
      expect(app.fakeApi.log, ['GET $pitchPath', 'GET $slotsPath 2026-12-27']);
      expect(tester.bar.first, 'Paz 27 Aralık · 00:00–01:00');
      expect(find.bySemanticsLabel('Favorilere ekle'), findsOneWidget);

      await app.back(tester);
      expect(app.location, AppRoutes.pitches);
    });

    testWidgets('"Kayıt ol" da günü ve saati taşır; geri dönünce seçim yerindedir', (tester) async {
      final app = await openSheet(tester);
      final link = tester.widget<CenteredLine>(inSheet(find.byType(CenteredLine)));
      expect((link.text, link.link!.text), ('Hesabın yok mu?', 'Kayıt ol'));
      link.link!.onTap();
      await tester.pumpAndSettle();
      expect(tester.widget<RegisterScreen>(find.byType(RegisterScreen)).returnTo, returnTo);

      app.fakeApi.reply(200, night);
      await app.back(tester);
      expect(app.location, '/pitches/4');
      expect(tester.selectedHour, '00:00');
    });

    testWidgets('sahip hesabıyla girilirse kendi ilk ekranı açılır', (tester) async {
      final app = await openSheet(tester);
      await app.logIn(tester, Visitor.owner, returnTo: returnTo);
      expect(app.location, AppRoutes.calendar);
      expect(app.canPop, isFalse);
    });
  });

  testWidgets('uzun sayfada son satır seçim çubuğunun üstündedir', (tester) async {
    final app = await openPitchPage(tester, size: const Size(360, 640));
    await tester.tapHour('21:00');
    final last = find.byType(CenteredLine);
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(last).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(BottomPanel)).dy - 18),
    );
    expect(app.fakeApi.log, isEmpty);
  });
}
