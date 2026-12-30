import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/app_menu.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/app_text_area.dart';
import 'package:sahabul/widgets/sheets/app_sheet.dart';
import 'package:sahabul/widgets/sheets/confirm_sheet.dart';
import 'package:sahabul/widgets/sheets/conflict_sheet.dart';
import 'package:sahabul/widgets/sheets/decision_sheet.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/select_sheet.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';

import '../support/screen.dart';
import '../support/test_app.dart';

const _screen = SizedBox.expand(key: ValueKey('ekran'));

void main() {
  BuildContext screenContext(WidgetTester tester) => tester.element(find.byKey(_screen.key!));

  Future<BuildContext> pumpBlank(WidgetTester tester, {Size size = const Size(360, 640)}) async {
    setScreen(tester, size);
    await pumpScreen(tester, const Scaffold(body: _screen));
    return screenContext(tester);
  }

  Future<TestApp> pumpApp(WidgetTester tester) async {
    setScreen(tester, const Size(360, 640));
    final app = TestApp(screens: {AppRoutes.pitches: (_, _) => _screen});
    await app.pump(tester);
    await app.logIn(tester, Visitor.player);
    await app.go(tester, AppRoutes.pitches);
    return app;
  }

  final sheet = find.byType(SheetFrame);
  const outside = Offset(180, 20);

  group('pencere', () {
    testWidgets('alt menüyü örter; karartılmış yere dokununca kapanır', (tester) async {
      await pumpApp(tester);
      unawaited(
        showAppSheet<void>(
          screenContext(tester),
          (_) => SheetFrame('Filtrele', const [Text('içerik')]),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(BottomSheet)).bottom, 640);
      expect(find.byType(AppMenu).hitTestable(), findsNothing);

      await tester.tapAt(outside);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.byKey(_screen.key!), findsOneWidget);
    });

    testWidgets('istek sürerken dokunma ve geri tuşu kapatmaz', (tester) async {
      final app = await pumpApp(tester);
      final busy = ValueNotifier(true);
      unawaited(
        showAppSheet<void>(
          screenContext(tester),
          (_) => ValueListenableBuilder(
            valueListenable: busy,
            builder: (_, busy, _) => SheetFrame('Filtrele', const [Text('içerik')], busy: busy),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tapAt(outside);
      await app.back(tester);
      expect(sheet, findsOneWidget);

      busy.value = false;
      await tester.pump();
      await app.back(tester);
      expect(sheet, findsNothing);
      expect(app.location, AppRoutes.pitches);
    });

    testWidgets('aşağı sürüklenince kapanmaz', (tester) async {
      final context = await pumpBlank(tester);
      unawaited(
        showAppSheet<void>(context, (_) => SheetFrame('Filtrele', const [SizedBox(height: 300)])),
      );
      await tester.pumpAndSettle();
      final top = tester.getRect(sheet).top;
      await tester.fling(find.text('Filtrele'), const Offset(0, 400), 2000);
      await tester.pumpAndSettle();
      expect(tester.getRect(sheet).top, top);
    });

    testWidgets('düğmesiz pencerede son parçanın altında 22 boşluk kalır', (tester) async {
      final context = await pumpBlank(tester);
      const last = SizedBox(key: ValueKey('son'), height: 60);
      unawaited(showAppSheet<void>(context, (_) => SheetFrame('Filtrele', const [last])));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(last.key!)).bottom, 640 - 22);
    });

    testWidgets('oturum düşünce kapanır', (tester) async {
      final app = await pumpApp(tester);
      unawaited(
        showAppSheet<void>(
          screenContext(tester),
          (_) => SheetFrame('Filtrele', const [Text('içerik')], busy: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);

      await app.session.expire(TestApp.sessionToken);
      await tester.pumpAndSettle();

      expect(sheet, findsNothing);
      expect(app.location, AppRoutes.login);
    });

    testWidgets('320 × 640 ekranda klavye açıkken taşmaz, düğme klavyenin üstündedir', (
      tester,
    ) async {
      for (final fullHeight in [false, true]) {
        final context = await pumpBlank(tester, size: const Size(320, 640));
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        unawaited(
          showAppSheet<void>(
            context,
            (_) => SheetFrame(
              'Filtrele',
              [for (var i = 0; i < 8; i++) AppField('Alan $i', TextEditingController())],
              footer: PrimaryButton('Uygula', () {}),
              error: 'Bağlantı kurulamadı. Yeniden dene.',
              fullHeight: fullHeight,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getRect(find.byType(PrimaryButton)).bottom, 340 - 22);
        expect(tester.getRect(sheet).top, greaterThanOrEqualTo(0));

        Navigator.pop(tester.element(sheet));
        await tester.pumpAndSettle();
        tester.view.viewInsets = FakeViewPadding.zero;
      }
    });

    testWidgets('en çok ekranın %85\'i yüksekliğindedir; kayan form hep o yüksekliktedir', (
      tester,
    ) async {
      final context = await pumpBlank(tester);
      for (final (count, fullHeight) in [(1, true), (20, false)]) {
        unawaited(
          showAppSheet<void>(
            context,
            (_) => SheetFrame('Filtrele', [
              for (var i = 0; i < count; i++) const SizedBox(height: 60),
            ], fullHeight: fullHeight),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(BottomSheet)).height, moreOrLessEquals(640 * 0.85));
        Navigator.pop(tester.element(sheet));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('kısa ekranda çok uzun başlık kendi içinde kayar, düğme görünür', (tester) async {
      final context = await pumpBlank(tester, size: const Size(320, 480));
      final title = List.filled(80, 'uzun').join(' ');
      unawaited(
        showAppSheet<void>(
          context,
          (_) => SheetFrame(title, const [Text('içerik')], footer: PrimaryButton('Kaydet', () {})),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryButton).hitTestable(), findsOneWidget);
      expect(find.text('içerik').hitTestable(), findsOneWidget);

      final top = tester.getTopLeft(find.text(title));
      await tester.dragFrom(top + const Offset(20, 20), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text(title)).dy, lessThan(top.dy));
    });

    testWidgets('hata yazısı düğmenin 8 üstünde, son alanın 16 altındadır', (tester) async {
      final context = await pumpBlank(tester);
      const last = SizedBox(key: ValueKey('son'), height: 60);
      unawaited(
        showAppSheet<void>(
          context,
          (_) => SheetFrame(
            'Başlık',
            const [last],
            footer: PrimaryButton('Kaydet', () {}),
            error: 'Olmadı.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      final error = tester.getRect(find.text('Olmadı.'));
      expect(error.top, tester.getRect(find.byKey(last.key!)).bottom + 16);
      expect(tester.getRect(find.byType(PrimaryButton)).top, error.bottom + 8);
    });
  });

  group('seçim penceresi', () {
    final provinces = [
      for (var i = 0; i < 40; i++) SelectOption(i, 'İl $i'),
      const SelectOption(76, 'Iğdır'),
      const SelectOption(77, 'Niğde'),
      for (var i = 100; i < 139; i++) SelectOption(i, 'İl $i'),
    ];

    // Başlık da kendi içinde kayabilir; satırlar son kayan alandadır.
    final rows = find.descendant(of: sheet, matching: find.byType(SingleChildScrollView)).last;

    testWidgets('seçili satır ortada açılır, dokunulan değer döner', (tester) async {
      final context = await pumpBlank(tester);
      final result = showSelectSheet<int>(
        context,
        'İl seç',
        () => provinces,
        selected: 76,
        search: 'İl ara',
      );
      await tester.pumpAndSettle();
      final list = tester.getRect(rows);
      final row = find.widgetWithText(OptionRow, 'Iğdır');
      expect(tester.getCenter(row).dy, moreOrLessEquals(list.center.dy, epsilon: 1));
      expect(tester.widget<OptionRow>(row).selected, isTrue);

      await tester.tap(find.text('Niğde'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, 77);
    });

    testWidgets('görünen seçili satır için liste kaymaz; kapatılınca null döner', (tester) async {
      final context = await pumpBlank(tester);
      final result = showSelectSheet<int>(context, 'İl seç', () => provinces, selected: 8);
      await tester.pumpAndSettle();
      expect(
        tester
            .state<ScrollableState>(find.descendant(of: rows, matching: find.byType(Scrollable)))
            .position
            .pixels,
        0,
      );
      await tester.tapAt(outside);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, isNull);
    });

    testWidgets('FR-22: arama Türkçe harfle süzer, pencere küçülmez', (tester) async {
      final context = await pumpBlank(tester);
      unawaited(
        showSelectSheet<int>(
          context,
          'İl seç',
          () => provinces,
          first: const SelectOption(-1, 'Bütün iller'),
          search: 'İl ara',
          emptyText: 'Bu adda il yok.',
        ),
      );
      await tester.pumpAndSettle();
      final height = tester.getSize(sheet).height;
      expect(find.text('Bütün iller'), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' ığ ');
      await tester.pumpAndSettle();
      expect(find.byType(OptionRow), findsOneWidget);
      expect(find.text('Iğdır'), findsOneWidget);
      expect(tester.getSize(sheet).height, height);

      await tester.enterText(find.byType(TextField), 'ig');
      await tester.pumpAndSettle();
      expect(find.byType(OptionRow), findsNothing);
      expect(find.text('Bu adda il yok.'), findsOneWidget);
      expect(tester.getSize(sheet).height, height);
    });

    testWidgets('gelmeyen liste "Yeniden dene" ile yüklenir', (tester) async {
      final context = await pumpBlank(tester);
      final requests = <Completer<List<SelectOption<int>>>>[];
      unawaited(
        showSelectSheet<int>(context, 'İl seç', () {
          requests.add(Completer());
          return requests.last.future;
        }, selected: 77),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SmallSpinner), findsOneWidget);

      requests.last.completeError(const ConnectionError());
      await tester.pumpAndSettle();
      expect(find.textContaining('Bağlantı kurulamadı.'), findsOneWidget);

      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pump();
      expect(find.byType(SmallSpinner), findsOneWidget);
      requests.last.complete(provinces);
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(find.text('Niğde').hitTestable(), findsOneWidget);
    });

    testWidgets('liste gelmeden kapanan pencere hata vermez', (tester) async {
      final context = await pumpBlank(tester);
      for (final answer in <void Function(Completer<List<SelectOption<int>>>)>[
        (request) => request.complete(provinces),
        (request) => request.completeError(const ConnectionError()),
      ]) {
        final request = Completer<List<SelectOption<int>>>();
        unawaited(showSelectSheet<int>(context, 'İl seç', () => request.future));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(sheet, findsOneWidget);
        await tester.tapAt(outside);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(sheet, findsNothing);
        answer(request);
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('onay penceresi', () {
    Future<bool> confirm(
      BuildContext context,
      Future<bool> Function() onConfirm, {
      Widget? extra,
      String? Function(ApiError)? errorText,
    }) => showConfirmSheet(
      context,
      'İptal edilsin mi?',
      'Ücretin iade edilir.',
      'İptal et',
      'Vazgeç',
      onConfirm,
      extra: extra,
      errorText: errorText,
    );

    testWidgets('işlem yapılınca true, vazgeçilince false döner', (tester) async {
      final context = await pumpBlank(tester);
      final request = Completer<bool>();
      var result = confirm(context, () => request.future);
      await tester.pumpAndSettle();
      await tester.tap(find.text('İptal et'));
      await tester.pump();
      await tester.tapAt(outside);
      await tester.tap(find.text('Vazgeç'), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(sheet, findsOneWidget, reason: 'istek sürerken kapanmaz');
      request.complete(true);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, isTrue);

      result = confirm(context, () async => true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, isFalse);
    });

    testWidgets('onConfirm false döndürünce açık kalır', (tester) async {
      final context = await pumpBlank(tester);
      unawaited(confirm(context, () async => false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İptal et'));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
    });

    testWidgets('hata düğmenin üstünde yazar, koda özel yazı öncelidir', (tester) async {
      final context = await pumpBlank(tester);
      late AppError failure;
      unawaited(
        confirm(
          context,
          () async => throw failure,
          errorText: (error) => error.code == 'TOO_LATE' ? 'Süre doldu.' : null,
        ),
      );
      await tester.pumpAndSettle();
      for (final (error, text) in [
        (const ConnectionError(), 'Bağlantı kurulamadı. Yeniden dene.'),
        (const ServerError(), 'Bir sorun oluştu. Yeniden dene.'),
        (const ApiError(status: 409, code: 'TOO_LATE'), 'Süre doldu.'),
        (const ApiError(status: 409, code: 'BILINMEYEN'), 'Bir sorun oluştu. Yeniden dene.'),
      ]) {
        failure = error;
        await tester.tap(find.text('İptal et'));
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('yazı alanı olan pencere klavye açıkken kapatılınca hata oluşmaz', (tester) async {
      final context = await pumpBlank(tester, size: const Size(360, 800));
      final result = confirm(context, () async => true, extra: const _ReasonField());
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Gerekçe');
      await tester.tapAt(outside);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('karar penceresi seçilen kararla kapanır; düğmesiz de açılır', (tester) async {
    final context = await pumpBlank(tester);
    for (final (label, decision) in [
      ('Reddet', SheetDecision.reject),
      ('Onayla', SheetDecision.approve),
    ]) {
      final result = showDecisionSheet(
        context,
        'Merkez Halı Saha',
        const [Text('içerik')],
        reject: 'Reddet',
        approve: 'Onayla',
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Reddet')).dx,
        lessThan(tester.getCenter(find.text('Onayla')).dx),
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(await result, decision);
    }

    unawaited(showDecisionSheet(context, 'Merkez Halı Saha', const [Text('içerik')]));
    await tester.pumpAndSettle();
    expect(find.text('Reddet'), findsNothing);
  });

  testWidgets('çakışma penceresi dokunulan rezervasyonun kimliğini döndürür', (tester) async {
    final context = await pumpBlank(tester);
    final conflicts = [
      SlotConflict.booking(
        id: 7,
        startsAt: DateTime.utc(2026, 12, 26, 21),
        customerName: 'Can Su',
        byPhone: false,
        price: 1500,
      ),
      SlotConflict.booking(
        id: 8,
        startsAt: DateTime.utc(2026, 12, 26, 22),
        customerName: 'Ece Kaya',
        byPhone: true,
        price: 1500,
      ),
      SlotConflict.pendingPayment(
        startsAt: DateTime.utc(2026, 12, 27, 20),
        freeAt: DateTime.utc(2026, 12, 24, 18, 7),
      ),
    ];
    Future<int?> open() => showConflictSheet(context, 'Saatler dolu', 'Önce iptal et.', conflicts);

    var result = open();
    await tester.pumpAndSettle();
    expect(find.text('Cmt 26 Ara, 21:00'), findsOneWidget);
    expect(find.text('Can Su · Uygulama · 1.500 TL'), findsOneWidget);
    expect(find.text('Ece Kaya · Telefon · 1.500 TL'), findsOneWidget);
    expect(find.text("Ödeme bekliyor · En geç 18:07'de boşalır"), findsOneWidget);
    for (final icon in [LucideIcons.calendar, LucideIcons.phone, LucideIcons.timer]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
    expect(find.byIcon(LucideIcons.chevronRight), findsNWidgets(2));

    await tester.tap(find.text('Paz 27 Ara, 20:00'));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget, reason: 'ödeme bekleyen satıra dokunulmaz');
    await tester.tap(find.text('Ece Kaya · Telefon · 1.500 TL'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(await result, 8);

    result = open();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(await result, isNull);
  });
}

/// Ekranın verdiği, kendi `controller`'ı olan alan.
class _ReasonField extends StatefulWidget {
  const _ReasonField();

  @override
  State<_ReasonField> createState() => _ReasonFieldState();
}

class _ReasonFieldState extends State<_ReasonField> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextArea('Gerekçe', _reason, 500);
}
