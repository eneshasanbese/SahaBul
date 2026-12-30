import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/pitch/photo_grid.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _eveningLabel = 'Akşam fiyatı ne zaman başlasın?';
const _leaveTitle = 'Kaydetmeden çıkılsın mı?';
const _warning = '**Fiyatlar tamamlanmadan** saha oyunculara görünmez.';
const _bothMissing = 'Gündüz ve akşam fiyatını yaz.';

const _prices = {
  'weekdayDay': 900,
  'weekdayEvening': 1500,
  'weekendDay': 1250.5,
  'weekendEvening': 1800,
  'eveningStartHour': 18,
};
const _missing = {'status': 'PRICES_MISSING', 'pricesMissing': true};

/// Alanların ekrandaki sırası.
const _weekdayDay = 0;
const _weekdayEvening = 1;
const _weekendDay = 2;
const _weekendEvening = 3;

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester, [Map<String, dynamic> pitch = _missing]) async {
    app = await openPitch(tester, pitch: pitch, tab: 'prices');
  }

  Finder field(int index) => find.byType(EditableText).at(index);
  List<String> texts(WidgetTester tester) => [
    for (final field in tester.widgetList<EditableText>(find.byType(EditableText)))
      field.controller.text,
  ];

  Future<void> enter(WidgetTester tester, int index, String text) async {
    await tester.enterText(field(index), text);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, List<String> prices) async {
    for (final (index, price) in prices.indexed) {
      await enter(tester, index, price);
    }
  }

  Future<void> selectEvening(WidgetTester tester, String hour) async {
    await tester.tapText(_eveningLabel, of: SelectField);
    final option = find.widgetWithText(OptionRow, hour);
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
  }

  String? evening(WidgetTester tester) =>
      tester.widget<SelectField>(find.byType(SelectField)).value;

  /// Hafta içi ve hafta sonu çiftinin ortak hata yazısı.
  List<String?> pairErrors(WidgetTester tester) => [
    for (final pair in tester.widgetList<FieldPair>(find.byType(FieldPair))) pair.error,
  ];

  /// Kenarı hata renginde olan fiyat alanları.
  List<int> invalidFields(WidgetTester tester) => [
    for (final (index, pair) in tester.widgetList<FieldPair>(find.byType(FieldPair)).indexed)
      for (final (side, field) in [pair.first, pair.second].indexed)
        if ((field as dynamic).error != null) index * 2 + side,
  ];

  testWidgets('FR-17: kayıtlı fiyatlar noktasız gelir, uyarı kutusu yoktur', (tester) async {
    await open(tester, {'prices': _prices});
    expect(texts(tester), ['900', '1500', '1250,50', '1800']);
    expect(evening(tester), '18:00');
    expect(tester.widget<InfoBox>(find.byType(InfoBox)).text, startsWith('Yeni fiyat, yapılmış'));
    expect(find.text('Cumartesi ve pazar.'), findsOneWidget);
    expect(
      find.text('Gece yarısından sonraki saat, başladığı günün akşam fiyatıyla satılır.'),
      findsOneWidget,
    );
  });

  testWidgets('FR-17: boş form gönderilmez; yazı dolan alana göre değişir', (tester) async {
    await open(tester);
    expect(tester.widgetList<InfoBox>(find.byType(InfoBox)).first.text, _warning);
    expect(find.text('TL'), findsNWidgets(4));
    await tester.submit('Kaydet');
    expect(app.fakeApi.requests, isEmpty);
    expect(pairErrors(tester), [_bothMissing, _bothMissing]);
    expect(invalidFields(tester), [0, 1, 2, 3]);
    expect(tester.errorOf(_eveningLabel), 'Bir saat seç.');

    await enter(tester, _weekdayDay, '900');
    expect(pairErrors(tester), ['Akşam fiyatını yaz.', _bothMissing]);
    expect(invalidFields(tester), [1, 2, 3]);
    await enter(tester, _weekendEvening, '900');
    expect(pairErrors(tester), ['Akşam fiyatını yaz.', 'Gündüz fiyatını yaz.']);
    await enter(tester, _weekdayEvening, '900');
    expect(pairErrors(tester), [null, 'Gündüz fiyatını yaz.']);
    expect(find.text(_bothMissing), findsNothing);
    await selectEvening(tester, '00:00');
    expect(tester.errorOf(_eveningLabel), isNull);
    expect(evening(tester), '00:00');
  });

  for (final (day, evening, error) in const [
    ('0', '900', "Fiyat 0'dan büyük olmalı."),
    ('900', '123456789', 'Geçerli bir fiyat yaz.'),
    ('1,234', '0', "Fiyat 0'dan büyük olmalı."),
    ('0', '', 'Akşam fiyatını yaz.'),
    ('', '1.5000', 'Gündüz fiyatını yaz.'),
  ]) {
    testWidgets('FR-17: gündüz "$day", akşam "$evening": $error', (tester) async {
      await open(tester);
      await fill(tester, [day, evening, '900', '900']);
      await selectEvening(tester, '18:00');
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests, isEmpty);
      expect(pairErrors(tester), [error, null]);
      expect(find.text(error), findsOneWidget);
      expect(invalidFields(tester), [if (day != '900') 0, if (evening != '900') 1]);
    });
  }

  testWidgets('FR-17: kaydedince uyarı kalkar, sahanın durumu değişir', (tester) async {
    await open(tester);
    await fill(tester, ['900', '1.500', '1250,50', '1800,00']);
    await selectEvening(tester, '18:00');
    app.fakeApi.reply(200, pitchDetailJson({'prices': _prices, 'photoIds': <int>[]}));
    await tester.submit('Kaydet');
    expect('${app.fakeApi.requests.single}', 'PUT $pitchPath/prices');
    expect(app.fakeApi.requests.single.body, _prices);
    expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
    expect(find.byType(InfoBox), findsOneWidget);

    await tester.tap(tester.tab('Bilgiler'));
    await tester.pumpAndSettle();
    expect(find.text(_leaveTitle), findsNothing);
    expect(find.text('Oyuncular sahayı görür ve saat ayırabilir.'), findsOneWidget);
    expect(tester.widget<PhotoGrid>(find.byType(PhotoGrid)).photoUrls, hasLength(2));
  });

  testWidgets('backend\'in reddettiği fiyat çiftinin altında yazar', (tester) async {
    await open(tester, {'prices': _prices});
    await enter(tester, _weekendDay, '1000');
    app.fakeApi.error(
      'VALIDATION_FAILED',
      status: 400,
      fields: {'weekendDay': 'Geçerli bir fiyat yaz.'},
    );
    await tester.submit('Kaydet');
    expect(pairErrors(tester), [null, 'Geçerli bir fiyat yaz.']);
    expect(invalidFields(tester), [_weekendDay]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('bağlantı kopunca yazılan kalır; sürerken sekme değişmez', (tester) async {
    await open(tester, {'prices': _prices});
    await enter(tester, _weekdayDay, '950');
    final held = app.fakeApi.hold();
    await tester.submit('Kaydet', settle: false);
    await tester.pumpBusy();
    await tester.tap(tester.tab('Bilgiler'));
    await tester.pumpBusy();
    expect(find.text(_leaveTitle), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpBusy();
    expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 2);
    expect(find.text(_leaveTitle), findsNothing);

    held.offline();
    await tester.pumpAndSettle();
    expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
    expect(texts(tester).first, '950');
    app.fakeApi.reply(
      200,
      pitchDetailJson({
        'prices': {..._prices, 'weekdayDay': 950},
      }),
    );
    await tester.tapText('Yeniden dene');
    expect(app.fakeApi.requests.last.body, {..._prices, 'weekdayDay': 950});
    expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
  });

  group('çıkış onayı', () {
    testWidgets('aynı tutarın başka yazılışı değişiklik değildir', (tester) async {
      await open(tester, {'prices': _prices});
      await fill(tester, ['900,', '1.500,00', '1250.50', '1.800']);
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    for (final (description, text) in const [
      ('başka tutar', '950'),
      ('silinen tutar', ''),
      ('geçersiz yazı', '9,,'),
    ]) {
      testWidgets('$description sorar', (tester) async {
        await open(tester, {'prices': _prices});
        await enter(tester, _weekdayDay, text);
        await app.back(tester);
        expect(find.text(_leaveTitle), findsOneWidget);
        expect(find.text('Fiyatlarda yaptığın değişiklik silinir.'), findsOneWidget);
      });
    }

    testWidgets('fiyatı olmayan sahada yazılan 0 ve seçilen saat sorar', (tester) async {
      await open(tester);
      await enter(tester, _weekdayDay, '0');
      await app.back(tester);
      expect(find.text(_leaveTitle), findsOneWidget);
      await tester.tapText('Düzenlemeye devam et');
      await enter(tester, _weekdayDay, '');
      await selectEvening(tester, '18:00');
      await app.back(tester);
      expect(find.text(_leaveTitle), findsOneWidget);
    });
  });

  testWidgets('arkada yenilenince yazılan kalır, dokunulmamış form yenilenir', (tester) async {
    await open(tester, {'prices': _prices});
    Future<void> refreshWith(int weekdayDay) async {
      app.router.router.push(AppRoutes.pitchReviews(9));
      await tester.pumpAndSettle();
      app.fakeApi.reply(
        200,
        pitchDetailJson({
          'prices': {..._prices, 'weekdayDay': weekdayDay},
        }),
      );
      await app.back(tester);
    }

    await refreshWith(1000);
    expect(texts(tester).first, '1000');
    await enter(tester, _weekdayEvening, '1600');
    await refreshWith(1100);
    expect(texts(tester).take(2), ['1000', '1600']);
  });

  testWidgets('fiyat alanına yalnız rakam, nokta ve virgül yazılır', (tester) async {
    await open(tester);
    await enter(tester, _weekdayDay, '1.500 TL');
    expect(texts(tester).first, '1.500');
    final input = tester.widget<EditableText>(field(_weekdayDay));
    expect(input.keyboardType, const TextInputType.numberWithOptions(decimal: true));
  });

  testWidgets('kısa ekranda sayfa ilk hatalı çifte kayar', (tester) async {
    await open(tester, {'prices': _prices});
    setScreen(tester, const Size(360, 480));
    await tester.pumpAndSettle();
    await enter(tester, _weekdayDay, '');
    await tester.dragUntilVisible(
      tester.button('Kaydet'),
      find.byType(CustomScrollView),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.submit('Kaydet');
    final error = tester.getRect(find.text('Gündüz fiyatını yaz.'));
    expect(error.top, greaterThan(90));
    expect(error.bottom, lessThan(480));
  });
}
