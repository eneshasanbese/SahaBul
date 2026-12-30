import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_card_json.dart';
import '../../support/search_screen.dart';
import '../../support/test_app.dart';

const _page = {'page': 0, 'size': 20};
const _timeError = 'Tarih ve saati birlikte seç.';
const _priceError = 'Geçerli bir fiyat yaz.';

void main() {
  late TestApp app;

  Future<void> open(WidgetTester tester) async {
    app = await openSearch(tester);
    await tester.openFilter();
  }

  Future<void> selectTime(WidgetTester tester, {String day = 'Cmt 26 Aralık', String? hour}) async {
    await tester.select('İl', 'İstanbul');
    await tester.select('Tarih', day);
    if (hour != null) await tester.select('Saat', hour);
  }

  /// Filtreyi uygular; [pitches] yeni listedir.
  Future<void> show(WidgetTester tester, {List<Map<String, dynamic>>? pitches}) async {
    app.fakeApi.reply(200, pageJson(pitches ?? pitchCards(1, 1)));
    await tester.submit(showPitches);
    expect(find.byType(SheetFrame), findsNothing);
  }

  /// "Sahaları göster" pencereyi kapatmaz ve istek göndermez.
  Future<void> expectRefused(WidgetTester tester) async {
    app.fakeApi.requests.clear();
    await tester.submit(showPitches);
    expect(find.byType(SheetFrame), findsOneWidget);
    expect(app.fakeApi.pitchRequests, isEmpty);
  }

  group('FR-22: Filtrele penceresi', () {
    testWidgets('il seçilmeden ilçe, tarih ve saat açılmaz', (tester) async {
      await open(tester);
      const fields = ['İlçe', 'Tarih', 'Saat'];
      expect([for (final label in fields) tester.isEnabled(label)], [false, false, false]);
      expect(find.text('Tarih ve saat için önce il seç.'), findsOneWidget);
      expect(find.text('İsteğe bağlı'), findsOneWidget);

      await tester.select('İl', 'İstanbul');
      expect([for (final label in fields) tester.isEnabled(label)], [true, true, true]);
      expect(find.text('Tarih ve saat için önce il seç.'), findsNothing);
    });

    testWidgets('bütün alanlar istekte, etiketlerde ve kartta görünür', (tester) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      await tester.select('İlçe', 'Kadıköy');
      await tester.enter('En az fiyat', '900');
      await tester.enter('En çok fiyat', '1.600,50');
      await tester.tap(find.text('4 ve üstü'));
      await show(
        tester,
        pitches: [
          pitchCardJson(1, {'slotPrice': 1500}),
        ],
      );
      expect(app.fakeApi.pitchRequests.single.query, {
        'provinceId': 34,
        'districtId': 444,
        'date': '2026-12-26',
        'hour': 21,
        'minPrice': 900,
        'maxPrice': 1600.5,
        'minRating': 4,
        ..._page,
      });
      expect(tester.chips, [
        'İstanbul, Kadıköy',
        'Cmt 26 Ara, 21:00',
        '900–1.600,50 TL',
        '4 ve üstü',
      ]);
      expect(tester.filterCount, 4);
      expect(find.text('21:00 · 1.500 TL'), findsOneWidget);
      expect(find.text('1 saha bulundu'), findsOneWidget);

      await tester.tap(find.text('İşletme 1'));
      await tester.pumpAndSettle();
      expect(app.location, '/pitches/1?date=2026-12-26&hour=21');
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await app.back(tester);
      expect(tester.filterCount, 4);
      expect(app.fakeApi.pitchRequests.last.query['hour'], 21);

      await tester.openFilter();
      expect(
        [
          for (final label in const ['İl', 'İlçe', 'Tarih', 'Saat']) tester.valueOf(label),
        ],
        ['İstanbul', 'Kadıköy', 'Cmt 26 Aralık', '21:00'],
      );
      expect(tester.textOf('En az fiyat'), '900');
      expect(tester.textOf('En çok fiyat'), '1600,50');
      expect(tester.widget<SegmentedPicker>(find.byType(SegmentedPicker)).selected, 2);
    });

    testWidgets('etikete dokununca o filtre kalkar; il ile tarih ve saat de kalkar', (
      tester,
    ) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      await tester.tap(find.text('3 ve üstü'));
      await show(tester);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.tap(find.text('İstanbul'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests.last.query, {'minRating': 3, ..._page});
      expect(tester.chips, ['3 ve üstü']);
    });

    testWidgets('karartılmış yerden kapanınca filtre değişmez', (tester) async {
      await open(tester);
      await tester.select('İl', 'İstanbul');
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(find.byType(SheetFrame), findsNothing);
      expect(app.fakeApi.pitchRequests, isEmpty);
      expect(tester.filterCount, 0);
      await tester.openFilter();
      expect(tester.valueOf('İl'), isNull);
    });

    testWidgets('"Temizle" bütün alanları boşaltır, uygulanınca istek parametresizdir', (
      tester,
    ) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      await tester.enter('En az fiyat', '900');
      await tester.enter('En çok fiyat', '1600');
      await tester.tap(find.text('3 ve üstü'));
      await show(tester);
      await tester.openFilter();
      app.fakeApi.requests.clear();
      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests, isEmpty);
      expect(tester.filterCount, 4);
      await show(tester);
      expect(app.fakeApi.pitchRequests.single.query, _page);
      expect(tester.chips, isEmpty);
      expect(tester.filterCount, 0);
    });

    testWidgets('"Temizle" hata yazılarını da siler', (tester) async {
      await open(tester);
      await selectTime(tester);
      await tester.enter('En az fiyat', '123456789');
      await expectRefused(tester);
      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();
      expect(find.text(_timeError), findsNothing);
      expect(find.text(_priceError), findsNothing);
      expect(tester.errorOf('En az fiyat'), isNull);
    });

    testWidgets('yazılan arama ve filtre tek istekte gider', (tester) async {
      await open(tester);
      await tester.tap(find.text('3 ve üstü'));
      await show(tester);
      app.fakeApi.requests.clear();
      await tester.type('mer ', wait: 100);
      app.fakeApi.reply(200, pageJson(pitchCards(1, 1)));
      await tester.tap(find.text('3 ve üstü'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(app.fakeApi.pitchRequests.single.query, {'search': 'mer', ..._page});
    });

    testWidgets('pencere açılınca aramanın klavyesi kapanır ve geri gelmez', (tester) async {
      app = await openSearch(tester);
      await tester.showKeyboard(tester.searchInput);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.openFilter();
      expect(tester.testTextInput.isVisible, isFalse);
      await app.back(tester);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('FR-22: il ve ilçe', () {
    testWidgets('il değişince ilçe boşalır, tarih ve saat kalır', (tester) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      await tester.select('İlçe', 'Kadıköy');
      await tester.select('İl', 'İstanbul');
      expect(tester.valueOf('İlçe'), 'Kadıköy');

      await tester.select('İl', 'Adana');
      expect(tester.valueOf('İlçe'), isNull);
      expect((tester.valueOf('Tarih'), tester.valueOf('Saat')), ('Cmt 26 Aralık', '21:00'));
      await tester.openField('İlçe');
      expect(tester.options, ['Bütün ilçeler', 'Aladağ', 'Ceyhan']);
    });

    testWidgets('"Bütün ilçeler" ilçeyi kaldırır, ararken görünmez', (tester) async {
      await open(tester);
      await tester.select('İl', 'İstanbul');
      await tester.openField('İlçe');
      OptionRow all() => tester.widget(find.widgetWithText(OptionRow, 'Bütün ilçeler'));
      expect(all().selected, isTrue);
      await tester.choose('Kadıköy');
      await tester.openField('İlçe');
      expect(all().selected, isFalse);
      await tester.enterText(
        find.descendant(of: find.byType(SheetFrame).last, matching: find.byType(EditableText)),
        'kad',
      );
      await tester.pumpAndSettle();
      expect(tester.options, ['Kadıköy']);
      await app.back(tester);
      expect(tester.valueOf('İlçe'), 'Kadıköy');

      await tester.select('İlçe', 'Bütün ilçeler');
      expect(tester.valueOf('İlçe'), isNull);
      await show(tester);
      expect(app.fakeApi.pitchRequests.single.query, {'provinceId': 34, ..._page});
    });
  });

  group('FR-22: tarih ve saat', () {
    testWidgets('bugünün yalnız başlamamış saatleri listelenir', (tester) async {
      await open(tester);
      await tester.select('İl', 'İstanbul');
      await tester.openField('Saat');
      expect(tester.options, hasLength(24));
      await app.back(tester);
      await tester.openField('Tarih');
      expect(tester.options, hasLength(15));
      expect(tester.options.first, 'Cmt 26 Aralık');
      await tester.choose('Cmt 26 Aralık');
      await tester.openField('Saat');
      expect((tester.options.first, tester.options.last), ('15:00', '23:00'));
    });

    testWidgets('ikisinden biri eksikse boş alan hatalıdır', (tester) async {
      await open(tester);
      await selectTime(tester);
      await expectRefused(tester);
      expect(find.text(_timeError), findsOneWidget);
      expect((tester.errorOf('Tarih'), tester.errorOf('Saat')), (null, ''));

      await tester.select('Saat', '21:00');
      expect(find.text(_timeError), findsNothing);
      expect(tester.errorOf('Saat'), isNull);
    });

    testWidgets('yalnız saat seçiliyse tarih hatalıdır; tarih seçilince yazı silinir', (
      tester,
    ) async {
      await open(tester);
      await tester.select('İl', 'İstanbul');
      await tester.select('Saat', '10:00');
      await expectRefused(tester);
      expect((tester.errorOf('Tarih'), tester.errorOf('Saat')), ('', null));

      // Bugün 10:00 başlamıştır; saat boşalır.
      await tester.select('Tarih', 'Cmt 26 Aralık');
      expect(find.text(_timeError), findsNothing);
      expect(tester.valueOf('Saat'), isNull);
    });

    testWidgets('pencere açılırken başlamış saat boşalır, etiket kalır', (tester) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      await show(tester);
      setTime(21);
      await tester.openFilter();
      expect((tester.valueOf('Tarih'), tester.valueOf('Saat')), ('Cmt 26 Aralık', null));
      expect(find.text(_timeError), findsNothing);
      expect(tester.chips, contains('Cmt 26 Ara, 21:00'));
    });

    testWidgets('pencere açıkken başlayan saat uygulanmaz', (tester) async {
      await open(tester);
      await selectTime(tester, hour: '21:00');
      setTime(21, 5);
      await expectRefused(tester);
      expect((tester.valueOf('Tarih'), tester.valueOf('Saat')), ('Cmt 26 Aralık', null));
      expect((tester.errorOf('Tarih'), tester.errorOf('Saat')), (null, ''));
      expect(find.text(_timeError), findsOneWidget);
    });

    testWidgets('günün son saati başladıysa tarih de boşalır ve hatalı olur', (tester) async {
      await open(tester);
      setTime(22, 50);
      await selectTime(tester, hour: '23:00');
      setTime(23, 1);
      await expectRefused(tester);
      expect((tester.valueOf('Tarih'), tester.valueOf('Saat')), (null, null));
      expect((tester.errorOf('Tarih'), tester.errorOf('Saat')), ('', null));
      expect(find.text(_timeError), findsOneWidget);
    });
  });

  group('FR-22: fiyat', () {
    testWidgets('en çok fiyat en azdan küçük olamaz, eşit olabilir', (tester) async {
      await open(tester);
      await tester.enter('En az fiyat', '1000');
      await tester.enter('En çok fiyat', '900');
      await expectRefused(tester);
      expect(find.text('En çok fiyat, en az fiyattan küçük olamaz.'), findsOneWidget);
      expect((tester.errorOf('En az fiyat'), tester.errorOf('En çok fiyat')), (null, ''));

      await tester.enter('En çok fiyat', '1000');
      await tester.pumpAndSettle();
      expect(tester.errorOf('En çok fiyat'), isNull);
      await show(tester);
      expect(tester.chips, ['1.000 TL']);
    });

    testWidgets('9 haneli fiyat hatalıdır; iki çiftin hatası birlikte görünür', (tester) async {
      await open(tester);
      await selectTime(tester);
      await tester.enter('En az fiyat', '123456789');
      await tester.enter('En çok fiyat', '900');
      await expectRefused(tester);
      expect(find.text(_priceError), findsOneWidget);
      expect(find.text(_timeError), findsOneWidget);
      expect((tester.errorOf('En az fiyat'), tester.errorOf('En çok fiyat')), ('', null));

      // Bir çift değişince yalnız onun yazısı silinir.
      await tester.enter('En az fiyat', '1');
      await tester.pumpAndSettle();
      expect(find.text(_priceError), findsNothing);
      expect(find.text(_timeError), findsOneWidget);
    });

    testWidgets('0 yazılan alan boş sayılır', (tester) async {
      await open(tester);
      await tester.enter('En az fiyat', '900');
      await tester.enter('En çok fiyat', '0');
      await show(tester);
      expect(app.fakeApi.pitchRequests.single.query, {'minPrice': 900, ..._page});
      expect(tester.chips, ['En az 900 TL']);
    });

    testWidgets('kısa ekranda hatalı çift görünür yere kayar', (tester) async {
      app = await openSearch(tester, size: const Size(320, 480), textScale: 2);
      await tester.openFilter();
      await selectTime(tester);
      await tester.ensureVisible(find.text('4 ve üstü'));
      await tester.pumpAndSettle();
      expect(find.byType(FieldPair).first.hitTestable(), findsNothing);
      await expectRefused(tester);
      final time = tester.getRect(find.byType(FieldPair).first);
      final sheet = tester.getRect(find.byType(SheetFrame));
      final button = tester.getRect(tester.button(showPitches));
      expect(find.text(_timeError).hitTestable(), findsOneWidget);
      expect(time.bottom, lessThanOrEqualTo(button.top));
      expect(time.bottom, greaterThan(sheet.top));
    });
  });
}
