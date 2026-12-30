import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/screens/business/business_screen.dart';
import 'package:sahabul/widgets/cards/info_card.dart';
import 'package:sahabul/widgets/cards/status_card.dart';
import 'package:sahabul/widgets/fields/field_box.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/labeled_field.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/error_view.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _mobileInvalid = 'Cep telefonu 5 ile başlar ve 10 hanedir.';
const _landlineInvalid = 'Sabit hat 2, 3 veya 4 ile, 0850 numarası 850 ile başlar.';
const _leaveTitle = 'Kaydetmeden çıkılsın mı?';

void main() {
  late TestApp app;

  Future<void> start(WidgetTester tester, Size size) async {
    setScreen(tester, size);
    app = TestApp(screens: screenBuilders);
    app.fakeApi.when('GET', '/api/provinces', 200, provincesJson);
    await app.pump(tester);
  }

  /// Onaylanmamış sahibin başvuru ekranını açar; başvuru yoksa [business] `null`'dır.
  Future<void> openApplication(
    WidgetTester tester, {
    Map<String, dynamic>? business,
    Size size = const Size(360, 1100),
  }) async {
    await start(tester, size);
    app.fakeApi.reply(business == null ? 204 : 200, business);
    await app.logIn(tester, Visitor.pendingOwner);
    expect('${app.fakeApi.requests.single}', 'GET /api/business');
    app.fakeApi.requests.clear();
  }

  /// Onaylı sahibin Hesabım'dan açılan ekranı.
  Future<void> openApproved(WidgetTester tester, {Size size = const Size(360, 1100)}) async {
    await start(tester, size);
    await app.logIn(tester, Visitor.owner);
    app.fakeApi.reply(200, businessJson('APPROVED'));
    await app.push(tester, AppRoutes.accountBusiness);
    app.fakeApi.requests.clear();
  }

  Future<void> pick(WidgetTester tester, String label, String option) async {
    await tester.tap(find.widgetWithText(SelectField, label));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OptionRow, option));
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enter('İşletme adı', ' Merkez Halı Saha ');
    await tester.enter('Numara', '5550000001');
    await pick(tester, 'İl', 'İstanbul');
    await pick(tester, 'İlçe', 'Kadıköy');
    await tester.enter('Açık adres', 'Örnek Mah. 1. Sok. No: 1');
    await tester.enter('Vergi numarası', '1234567890');
    await tester.pumpAndSettle();
    app.fakeApi.requests.clear();
  }

  String? placeError(WidgetTester tester) => tester.widget<FieldPair>(find.byType(FieldPair)).error;

  String? valueOf(WidgetTester tester, String label) =>
      tester.widget<SelectField>(find.widgetWithText(SelectField, label)).value;

  bool isEnabled(WidgetTester tester, String label) => tester
      .widget<FieldBox>(
        find.descendant(
          of: find.widgetWithText(LabeledField, label),
          matching: find.byType(FieldBox),
        ),
      )
      .enabled;

  Future<void> choose(WidgetTester tester, String phoneType) async {
    await tester.tap(find.text(phoneType));
    await tester.pumpAndSettle();
  }

  Future<void> tapBackIcon(WidgetTester tester) async {
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
  }

  group('FR-11: başvuru formu', () {
    testWidgets('başvuru yoksa boş form görünür', (tester) async {
      await openApplication(tester);

      expect(find.textContaining('İşletmeni tanıt.'), findsOneWidget);
      for (final label in ['İşletme adı', 'Numara', 'Açık adres', 'Vergi numarası']) {
        expect(tester.textOf(label), isEmpty, reason: label);
      }
      expect(valueOf(tester, 'İl'), isNull);
      expect(isEnabled(tester, 'İlçe'), isFalse);
      expect(find.text('5XX XXX XX XX'), findsOneWidget);
      expect(find.text('+90'), findsNothing);
      expect(find.text('En çok 30 hane, boşluksuz.'), findsOneWidget);
      expect(find.text('0/500'), findsOneWidget);
      expect(find.byType(StatusCard), findsNothing);
      expect(tester.button('Başvuruyu gönder'), findsOneWidget);
    });

    testWidgets('boş form gönderilmez, beş hata yazar', (tester) async {
      await openApplication(tester);
      await tester.submit('Başvuruyu gönder');

      expect(app.fakeApi.requests, isEmpty);
      expect(tester.errorOf('İşletme adı'), 'İşletme adını yaz.');
      expect(tester.errorOf('Numara'), _mobileInvalid);
      expect(placeError(tester), 'İl ve ilçe seç.');
      expect(tester.errorOf('İl'), isEmpty);
      expect(tester.errorOf('İlçe'), isNull);
      expect(tester.errorOf('Açık adres'), 'Açık adresi yaz.');
      expect(tester.errorOf('Vergi numarası'), 'Vergi numarasını yaz.');
    });

    for (final (field, size) in const [
      ('İşletme adı', Size(320, 480)),
      ('Numara', Size(320, 480)),
    ]) {
      testWidgets('sayfa ilk hatalı alana kayar: $field', (tester) async {
        await openApplication(tester, size: size);
        if (field == 'Numara') await tester.enter('İşletme adı', 'Merkez');
        await tester.pumpAndSettle();
        await tester.dragUntilVisible(
          tester.button('Başvuruyu gönder'),
          find.byType(CustomScrollView),
          const Offset(0, -100),
        );
        await tester.pumpAndSettle();
        expect(find.text(field).hitTestable(), findsNothing);

        await tester.submit('Başvuruyu gönder');
        expect(find.text(field).hitTestable(), findsOneWidget);
        expect(find.text(tester.errorOf(field)!).hitTestable(), findsOneWidget);
      });
    }

    testWidgets('alanın değeri değişince hatası kalkar', (tester) async {
      await openApplication(tester);
      await tester.submit('Başvuruyu gönder');

      await tester.enter('İşletme adı', 'M');
      await tester.enter('Numara', '5');
      await tester.enter('Açık adres', 'A');
      await tester.enter('Vergi numarası', '1');
      await pick(tester, 'İl', 'Adana');
      for (final label in ['İşletme adı', 'Numara', 'İl', 'İlçe', 'Açık adres', 'Vergi numarası']) {
        expect(tester.errorOf(label), isNull, reason: label);
      }
      expect(placeError(tester), isNull);
    });

    testWidgets('telefonun türü değişince numara kalır, hatası ve ipucu değişir', (tester) async {
      await openApplication(tester);
      await choose(tester, 'Sabit hat / 0850');
      expect(find.text('2XX XXX XX XX'), findsOneWidget);

      await tester.enter('Numara', '5550000001');
      await tester.submit('Başvuruyu gönder');
      expect(tester.errorOf('Numara'), _landlineInvalid);

      await choose(tester, 'Cep telefonu');
      expect(tester.textOf('Numara'), '555 000 00 01');
      expect(tester.errorOf('Numara'), isNull);
      await tester.submit('Başvuruyu gönder');
      expect(tester.errorOf('Numara'), isNull);

      await tester.enter('Numara', '8500000000');
      await tester.submit('Başvuruyu gönder');
      expect(tester.errorOf('Numara'), _mobileInvalid);
    });

    testWidgets('il seçilince ilçe açılır, il değişince ilçe boşalır', (tester) async {
      await openApplication(tester);
      await tester.tap(find.widgetWithText(SelectField, 'İlçe'));
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);

      await tester.tap(find.widgetWithText(SelectField, 'İl'));
      await tester.pumpAndSettle();
      expect(find.text('İl seç'), findsOneWidget);
      expect(tester.widget<SearchField>(find.byType(SearchField)).hint, 'İl ara');
      await tester.enterText(find.byType(EditableText).last, 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Eşleşen il yok.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'istan');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OptionRow, 'İstanbul'));
      await tester.pumpAndSettle();
      expect(isEnabled(tester, 'İlçe'), isTrue);

      await tester.submit('Başvuruyu gönder');
      expect(placeError(tester), 'İlçe seç.');
      expect(tester.errorOf('İl'), isNull);
      expect(tester.errorOf('İlçe'), isEmpty);

      await tester.tap(find.widgetWithText(SelectField, 'İlçe'));
      await tester.pumpAndSettle();
      expect(find.text('İlçe seç'), findsOneWidget);
      expect(tester.widget<SearchField>(find.byType(SearchField)).hint, 'İlçe ara');
      expect(
        [for (final row in tester.widgetList<OptionRow>(find.byType(OptionRow))) row.text],
        ['Kadıköy', 'Kâğıthane'],
      );
      await tester.enterText(find.byType(EditableText).last, 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Eşleşen ilçe yok.'), findsOneWidget);
      await app.back(tester);

      await pick(tester, 'İlçe', 'Kadıköy');
      expect(placeError(tester), isNull);
      await pick(tester, 'İl', 'İstanbul');
      expect(valueOf(tester, 'İlçe'), 'Kadıköy');
      await pick(tester, 'İl', 'Adana');
      expect(valueOf(tester, 'İl'), 'Adana');
      expect(valueOf(tester, 'İlçe'), isNull);
    });

    testWidgets('il listesi gelmezse yeniden denenir, geldikten sonra bir daha istenmez', (
      tester,
    ) async {
      await openApplication(tester);
      app.fakeApi.when('GET', '/api/provinces', 500);
      await tester.tap(find.widgetWithText(SelectField, 'İl'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bir sorun oluştu.', findRichText: true), findsOneWidget);

      app.fakeApi.when('GET', '/api/provinces', 200, provincesJson);
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OptionRow, 'Adana'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.requests, hasLength(2));

      await pick(tester, 'İl', 'İstanbul');
      await pick(tester, 'İlçe', 'Kadıköy');
      expect(app.fakeApi.requests, hasLength(2));
    });
  });

  group('FR-11: gönderme', () {
    testWidgets('gövde backend\'in beklediği gibidir, sonra "İnceleniyor" görünür', (tester) async {
      await openApplication(tester);
      await fillForm(tester);
      app.fakeApi.reply(200, businessJson('PENDING', {'phone': '+905550000001'}));
      await tester.submit('Başvuruyu gönder');

      final request = app.fakeApi.requests.single;
      expect('$request', 'PUT /api/business/application');
      expect(request.body, {
        'name': 'Merkez Halı Saha',
        'phone': '+905550000001',
        'districtId': 444,
        'address': 'Örnek Mah. 1. Sok. No: 1',
        'taxNumber': '1234567890',
      });

      expect(find.text('İnceleniyor'), findsOneWidget);
      expect(
        find.text('Başvurun yöneticinin kararını bekliyor. Sonuç bildirimle gelir.'),
        findsOneWidget,
      );
      expect(find.text('Başvurun'), findsOneWidget);
      expect(
        [
          for (final item in tester.widget<InfoCard>(find.byType(InfoCard)).items)
            (item.label, item.value),
        ],
        [
          ('İşletme adı', 'Merkez Halı Saha'),
          ('Telefon', '+90 555 000 00 01'),
          ('İl / ilçe', 'İstanbul / Kadıköy'),
          ('Açık adres', 'Örnek Mah. 1. Sok. No: 1'),
          ('Vergi numarası', '1234567890'),
        ],
      );
      expect(find.byType(LabeledField), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('vergi numarası kullanılıyorsa alanında yazar', (tester) async {
      await openApplication(tester);
      await fillForm(tester);
      const message = 'Bu vergi numarasıyla başvuru yapılmış.';
      app.fakeApi.error('TAX_NUMBER_IN_USE', status: 409, fields: {'taxNumber': message});
      await tester.submit('Başvuruyu gönder');

      expect(tester.errorOf('Vergi numarası'), message);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('silinmiş ilçe alan çiftinde yazar', (tester) async {
      await openApplication(tester);
      await fillForm(tester);
      app.fakeApi.error('NOT_FOUND', status: 404, fields: {'districtId': 'İlçe bulunamadı.'});
      await tester.submit('Başvuruyu gönder');

      expect(placeError(tester), 'İlçe bulunamadı.');
      expect(tester.errorOf('İlçe'), isEmpty);
    });

    testWidgets('backend\'in reddettiği alana da kayar', (tester) async {
      await openApplication(tester, size: const Size(320, 480));
      Future<void> reveal(Finder finder) async {
        await tester.dragUntilVisible(finder, find.byType(CustomScrollView), const Offset(0, -60));
        await tester.pumpAndSettle();
      }

      await tester.enter('İşletme adı', 'Merkez');
      await reveal(find.text('Numara'));
      await tester.enter('Numara', '5550000001');
      await reveal(find.text('İl'));
      await pick(tester, 'İl', 'İstanbul');
      await reveal(find.text('İlçe'));
      await pick(tester, 'İlçe', 'Kadıköy');
      await reveal(find.text('Açık adres'));
      await tester.enter('Açık adres', 'Adres');
      await reveal(find.text('Vergi numarası'));
      await tester.enter('Vergi numarası', '123');
      await reveal(tester.button('Başvuruyu gönder'));

      app.fakeApi.error('VALIDATION_FAILED', status: 400, fields: {'name': 'Ad uygun değil.'});
      await tester.submit('Başvuruyu gönder');
      expect(find.text('Ad uygun değil.').hitTestable(), findsOneWidget);

      // Sayfanın başındayken şeritten yeniden deneyince hatalı alan aşağıda kalır.
      await reveal(tester.button('Başvuruyu gönder'));
      app.fakeApi.offline();
      await tester.submit('Başvuruyu gönder');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(find.text('Vergi numarası').hitTestable(), findsNothing);
      const message = 'Bu vergi numarasıyla başvuru yapılmış.';
      app.fakeApi.error('TAX_NUMBER_IN_USE', status: 409, fields: {'taxNumber': message});
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(find.text(message).hitTestable(), findsOneWidget);
    });

    testWidgets('bağlantı yoksa yazılanlar kalır, "Yeniden dene" aynı isteği gönderir', (
      tester,
    ) async {
      await openApplication(tester);
      await fillForm(tester);
      app.fakeApi.offline();
      await tester.submit('Başvuruyu gönder');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(tester.textOf('İşletme adı'), ' Merkez Halı Saha ');

      app.fakeApi.reply(200, businessJson('PENDING'));
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      final [first, second] = app.fakeApi.requests;
      expect('$second', '$first');
      expect(second.body, first.body);
      expect(find.text('İnceleniyor'), findsOneWidget);
    });

    testWidgets('istek sürerken ikinci istek gitmez', (tester) async {
      await openApplication(tester);
      await fillForm(tester);
      final held = app.fakeApi.hold();
      await tester.submit('Başvuruyu gönder', settle: false);
      expect(tester.isBusy('Başvuruyu gönder'), isTrue);
      await tester.submit('Başvuruyu gönder', settle: false);
      expect(app.fakeApi.requests, hasLength(1));

      held.reply(200, businessJson('PENDING'));
      await tester.pumpAndSettle();
      expect(find.text('İnceleniyor'), findsOneWidget);
    });

    testWidgets('FR-12: başvuru başka telefondan gönderildiyse son hâli açılır', (tester) async {
      await openApplication(tester);
      await fillForm(tester);
      app.fakeApi
        ..error('APPLICATION_NOT_EDITABLE', status: 409)
        ..reply(200, businessJson('PENDING'));
      await tester.submit('Başvuruyu gönder');

      expect(find.text('İnceleniyor'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('FR-12: reddedilen başvuru', () {
    testWidgets('gerekçeyle ve dolu formla gelir, vergi numarası da değişir', (tester) async {
      await openApplication(tester, business: businessJson('REJECTED'));

      expect(find.text('Reddedildi'), findsOneWidget);
      expect(find.text('Gerekçe: Açık adres eksik.', findRichText: true), findsOneWidget);
      expect(find.textContaining('İşletmeni tanıt.'), findsNothing);
      expect(tester.textOf('İşletme adı'), 'Merkez Halı Saha');
      expect(tester.widget<SegmentedPicker>(find.byType(SegmentedPicker)).selected, 1);
      expect(tester.textOf('Numara'), '216 000 00 00');
      expect(valueOf(tester, 'İl'), 'İstanbul');
      expect(valueOf(tester, 'İlçe'), 'Kadıköy');
      expect(tester.textOf('Açık adres'), 'Örnek Mah. 1. Sok. No: 1');

      await tester.enter('Vergi numarası', '999');
      app.fakeApi.reply(200, businessJson('PENDING', {'taxNumber': '999'}));
      await tester.submit('Yeniden gönder');
      expect((app.fakeApi.requests.single.body! as Map)['taxNumber'], '999');
      expect((app.fakeApi.requests.single.body! as Map)['phone'], '+902160000000');
      expect(find.text('İnceleniyor'), findsOneWidget);
    });

    testWidgets('seçili il ve ilçe pencerede işaretlidir', (tester) async {
      await openApplication(tester, business: businessJson('REJECTED'));
      for (final (label, value) in [('İl', 'İstanbul'), ('İlçe', 'Kadıköy')]) {
        await tester.tap(find.widgetWithText(SelectField, label));
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<OptionRow>(find.byType(OptionRow))
              .where((row) => row.selected)
              .single
              .text,
          value,
        );
        await app.back(tester);
      }
    });
  });

  group('FR-12: onay', () {
    testWidgets('onaylanınca form çizilmeden Takvim açılır', (tester) async {
      await start(tester, const Size(360, 1100));
      final held = app.fakeApi.hold();
      await app.session.open(TestApp.sessionToken, sessionUserOf(Visitor.pendingOwner));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SkeletonBox), findsNWidgets(8));

      held.reply(200, businessJson('APPROVED'));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.byType(LabeledField), findsNothing);
      }
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.calendar);
      expect(app.session.user, sessionUserOf(Visitor.pendingOwner).approved());
    });

    testWidgets('Takvim açılmasa da form çizilmez, iskelet kalır', (tester) async {
      setScreen(tester, const Size(360, 1100));
      app = TestApp(screens: {AppRoutes.calendar: (_, _) => const BusinessScreen(approved: false)});
      await app.pump(tester);
      app.fakeApi.reply(200, businessJson('APPROVED'));
      await app.session.open(TestApp.sessionToken, sessionUserOf(Visitor.owner));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(app.fakeApi.requests, hasLength(1));
      expect(find.byType(SkeletonBox), findsNWidgets(8));
      expect(find.byType(LabeledField), findsNothing);
    });

    testWidgets('uygulama öne gelince son hâl istenir', (tester) async {
      await openApplication(tester, business: businessJson('PENDING'));
      app.fakeApi.reply(200, businessJson('APPROVED'));
      await app.reopen(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('oturum bu sırada kapandıysa onay yeni oturuma yazılmaz', (tester) async {
      await start(tester, const Size(360, 1100));
      final held = app.fakeApi.hold();
      await app.session.open('eski', sessionUserOf(Visitor.pendingOwner));
      await tester.pump(const Duration(seconds: 1));
      await app.session.close();
      await tester.pump(const Duration(seconds: 1));
      await app.session.open('yeni', sessionUserOf(Visitor.player));

      held.reply(200, businessJson('APPROVED'));
      await tester.pumpAndSettle();
      expect(app.session.user, sessionUserOf(Visitor.player));
    });
  });

  group('FR-68: onaylı işletme', () {
    testWidgets('vergi numarası pasiftir ve gönderilmez, kaydedince ekranda kalınır', (
      tester,
    ) async {
      await openApproved(tester);
      expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);
      expect(isEnabled(tester, 'Vergi numarası'), isFalse);
      expect(find.text('Vergi numarası değiştirilemez.'), findsOneWidget);
      expect(find.byType(StatusCard), findsNothing);
      expect(find.textContaining('İşletmeni tanıt.'), findsNothing);

      await tester.enter('İşletme adı', 'Yeni Ad');
      app.fakeApi.reply(200, businessJson('APPROVED', {'name': 'Yeni Ad'}));
      await tester.submit('Kaydet');

      final request = app.fakeApi.requests.single;
      expect('$request', 'PUT /api/business');
      expect(request.body, {
        'name': 'Yeni Ad',
        'phone': '+902160000000',
        'districtId': 444,
        'address': 'Örnek Mah. 1. Sok. No: 1',
      });
      expect(app.location, AppRoutes.accountBusiness);
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
      final strip = tester.getRect(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
      );
      expect(tester.getTopLeft(tester.button('Kaydet')).dy - strip.bottom, 12);
    });

    testWidgets('şeritteki "Yeniden dene" de kaydedildiğini bildirir', (tester) async {
      await openApproved(tester);
      app.fakeApi
        ..offline()
        ..reply(200, businessJson('APPROVED'));
      await tester.submit('Kaydet');
      await tester.tap(stripText('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
    });
  });

  group('FR-68: çıkış onayı', () {
    for (final (name, leave) in [
      ('geri tuşu', (WidgetTester tester) => app.back(tester)),
      ('geri simgesi', tapBackIcon),
    ]) {
      testWidgets('$name değişiklik yoksa sormadan kapatır', (tester) async {
        await openApproved(tester);
        await leave(tester);
        expect(app.location, AppRoutes.calendar);
      });

      testWidgets('$name değişiklik varken onay ister', (tester) async {
        await openApproved(tester);
        await tester.enter('Açık adres', 'Yeni adres');
        await tester.pumpAndSettle();
        await leave(tester);
        expect(find.text(_leaveTitle), findsOneWidget);
        expect(find.text('İşletme bilgilerinde yaptığın değişiklik silinir.'), findsOneWidget);

        await tester.tap(find.text('Düzenlemeye devam et'));
        await tester.pumpAndSettle();
        expect(app.location, AppRoutes.accountBusiness);
        expect(tester.textOf('Açık adres'), 'Yeni adres');

        await leave(tester);
        await tester.submit('Kaydetmeden çık');
        expect(app.location, AppRoutes.calendar);
      });

      testWidgets('$name kaydetme sürerken çalışmaz', (tester) async {
        await openApproved(tester);
        final held = app.fakeApi.hold();
        await tester.submit('Kaydet', settle: false);
        await tester.pump();
        if (name == 'geri tuşu') {
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byIcon(LucideIcons.chevronLeft));
        }
        await tester.pump(const Duration(seconds: 1));
        expect(app.location, AppRoutes.accountBusiness);
        expect(find.text(_leaveTitle), findsNothing);

        held.reply(200, businessJson('APPROVED'));
        await tester.pumpAndSettle();
        await leave(tester);
        expect(app.location, AppRoutes.calendar);
      });
    }

    testWidgets('il değişikliği de sorar, yalnız boşluk eklemek sormaz', (tester) async {
      await openApproved(tester);
      await tester.enter('İşletme adı', 'Merkez Halı Saha  ');
      await tester.pumpAndSettle();
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);

      app.fakeApi.reply(200, businessJson('APPROVED'));
      await app.push(tester, AppRoutes.accountBusiness);
      await pick(tester, 'İl', 'Adana');
      await app.back(tester);
      expect(find.text(_leaveTitle), findsOneWidget);
    });

    testWidgets('kaydettikten sonra sormadan kapatır', (tester) async {
      await openApproved(tester);
      await tester.enter('Açık adres', 'Yeni adres ');
      app.fakeApi.reply(200, businessJson('APPROVED', {'address': 'Yeni adres'}));
      await tester.submit('Kaydet');
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('başvuru formunda sorulmaz', (tester) async {
      await openApplication(tester);
      await tester.enter('İşletme adı', 'Merkez');
      await tester.pumpAndSettle();
      await app.back(tester);
      expect(find.text(_leaveTitle), findsNothing);
    });

    testWidgets('oturum düşünce sormadan Giriş açılır', (tester) async {
      await openApproved(tester);
      await tester.enter('İşletme adı', 'Yeni Ad');
      app.fakeApi.error('UNAUTHENTICATED', status: 401);
      await tester.submit('Kaydet');
      expect(app.location, AppRoutes.login);
      expect(find.text(_leaveTitle), findsNothing);
    });
  });

  group('FR-64: durumlar ve yenileme', () {
    testWidgets('açılırken bağlantı yoksa başlık kalır, "Yeniden dene" yükler', (tester) async {
      await start(tester, const Size(360, 1100));
      app.fakeApi.offline();
      await app.logIn(tester, Visitor.pendingOwner);
      expect(find.text('İşletmem'), findsNWidgets(2));
      expect(find.byType(ErrorView), findsOneWidget);

      app.fakeApi.reply(204);
      await tester.submit('Yeniden dene');
      expect(tester.button('Başvuruyu gönder'), findsOneWidget);
    });

    testWidgets('başka menüye geçip dönünce yarım form kalır, düşen yenileme görünmez', (
      tester,
    ) async {
      await openApplication(tester);
      await tester.enter('İşletme adı', 'Yarım');
      await choose(tester, 'Sabit hat / 0850');
      await app.go(tester, AppRoutes.notifications);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.business);

      expect(app.fakeApi.requests, hasLength(1));
      expect(tester.textOf('İşletme adı'), 'Yarım');
      expect(find.text('2XX XXX XX XX'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets('yenileme değişmemiş formu yeniler, değişmişe dokunmaz', (tester) async {
      await openApplication(tester, business: businessJson('REJECTED'));
      app.fakeApi.reply(200, businessJson('REJECTED', {'name': 'İkinci Ad'}));
      await app.reopen(tester);
      expect(tester.textOf('İşletme adı'), 'İkinci Ad');

      await tester.enter('Açık adres', 'Yarım adres');
      app.fakeApi.reply(200, businessJson('REJECTED', {'name': 'Üçüncü Ad'}));
      await app.reopen(tester);
      expect(tester.textOf('İşletme adı'), 'İkinci Ad');
      expect(tester.textOf('Açık adres'), 'Yarım adres');
    });

    testWidgets('başvuru başka telefondan gönderilip reddedildiyse form baştan kurulur', (
      tester,
    ) async {
      await openApplication(tester);
      await tester.enter('İşletme adı', 'Yarım');
      app.fakeApi.reply(200, businessJson('REJECTED'));
      await app.reopen(tester);
      expect(find.text('Reddedildi'), findsOneWidget);
      expect(tester.textOf('İşletme adı'), 'Merkez Halı Saha');
    });

    testWidgets('boş formda seçilen telefon türü ve il yenilemeden sonra kalır', (tester) async {
      await openApplication(tester);
      await choose(tester, 'Sabit hat / 0850');
      app.fakeApi.reply(204);
      await app.reopen(tester);
      expect(find.text('2XX XXX XX XX'), findsOneWidget);

      await pick(tester, 'İl', 'Adana');
      app.fakeApi.reply(204);
      await app.reopen(tester);
      expect(valueOf(tester, 'İl'), 'Adana');
    });
  });

  testWidgets('FR-10: oyuncu İşletmem\'i açamaz', (tester) async {
    await start(tester, const Size(360, 740));
    await app.logIn(tester, Visitor.player);
    for (final path in [AppRoutes.business, AppRoutes.accountBusiness]) {
      await app.go(tester, path);
      expect(app.location, AppRoutes.pitches);
    }
    expect(app.fakeApi.requests, isEmpty);
  });
}
