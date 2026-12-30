import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/services/photo_picker.dart';
import 'package:sahabul/widgets/cards/info_box.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/fields/switch_row.dart';
import 'package:sahabul/widgets/pitch/day_hours_row.dart';
import 'package:sahabul/widgets/pitch/owner_suspended_view.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart';
import '../../support/test_app.dart';
import '../../support/working_hours_json.dart';

const _fromLabel = 'Değişiklik ne zaman başlasın?';
const _leaveTitle = 'Kaydetmeden çıkılsın mı?';
const _missingDays = 'Bütün günlerin saatini gir veya günü kapalı işaretle.';
const _saved = 'Değişiklikler kaydedildi.';
const _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

void main() {
  late TestApp app;

  Future<void> open(
    WidgetTester tester, {
    Map<String, dynamic>? hours,
    Map<String, dynamic> pitch = const {},
    Visitor visitor = Visitor.owner,
  }) async {
    Countdown.now = () => DateTime.utc(2026, 12, 24, 9);
    addTearDown(() => Countdown.now = DateTime.now);
    app = await openPitch(tester, visitor: visitor, pitch: pitch, hours: hours, tab: 'hours');
  }

  List<String> requests() => [for (final request in app.fakeApi.requests) '$request'];

  /// Günlerin ekrandaki saatleri, pazartesiden pazara.
  List<String> shown(WidgetTester tester) => [
    for (final day in _days)
      tester
          .widgetList<Text>(
            find.descendant(of: find.widgetWithText(DayHoursRow, day), matching: find.byType(Text)),
          )
          .last
          .data!,
  ];

  List<String> changed(WidgetTester tester) => [
    for (final row in tester.widgetList<DayHoursRow>(find.byType(DayHoursRow)))
      if (row.changed) row.day,
  ];

  List<String> boxes(WidgetTester tester) => [
    for (final box in tester.widgetList<InfoBox>(find.byType(InfoBox))) box.text,
  ];

  String? from(WidgetTester tester) =>
      tester.widget<SelectField>(find.widgetWithText(SelectField, _fromLabel)).value;

  Future<void> openDay(WidgetTester tester, String day) async {
    await tester.tap(find.widgetWithText(DayHoursRow, day));
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester, String field, String hour) async {
    await tester.tapText(field, of: SelectField);
    final option = find.widgetWithText(OptionRow, hour);
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
  }

  /// Açık günün saatlerini değiştirir.
  Future<void> setDay(
    WidgetTester tester,
    String day,
    String open,
    String close, {
    bool everyDay = false,
  }) async {
    await openDay(tester, day);
    await select(tester, 'Açılış', open);
    await select(tester, 'Kapanış', close);
    if (everyDay) await tester.tapText('Bütün günlere uygula');
    await tester.submit('Tamam');
  }

  Future<void> openCalendar(WidgetTester tester) => tester.tapText(_fromLabel, of: SelectField);

  /// Açılan aydan [months] ay sonrasının (eksiyse öncesinin) [day] gününü seçer.
  Future<void> selectFrom(WidgetTester tester, int day, {int months = 0}) async {
    await openCalendar(tester);
    final arrow = months < 0 ? LucideIcons.chevronLeft : LucideIcons.chevronRight;
    for (var month = 0; month < months.abs(); month++) {
      await tester.tap(
        find.descendant(of: find.byType(MonthCalendar), matching: find.byIcon(arrow)),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.descendant(of: find.byType(MonthCalendar), matching: find.text('$day')));
    await tester.pumpAndSettle();
  }

  /// Kaydetme cevabı ve ardından yenilenen saha.
  void replySaved(Map<String, dynamic> hours, [Map<String, dynamic> pitch = const {}]) =>
      app.fakeApi
        ..reply(200, hours)
        ..reply(200, pitchDetailJson(pitch));

  group('açılış', () {
    testWidgets('kayıtlı saatler, not ve bugün', (tester) async {
      await open(tester, hours: workingHoursJson(current: weekJson({1: null, 7: (9, 22)})));
      expect(shown(tester), [
        'Kapalı',
        for (var day = 2; day <= 6; day++) '10:00–02:00',
        '09:00–22:00',
      ]);
      expect(changed(tester), isEmpty);
      expect(boxes(tester), isEmpty);
      expect(from(tester), 'Bugün');
      expect(find.text('Geçmiş günler değişmez.'), findsOneWidget);
      expect(
        find.text(
          'Saatler tam saattir. Gece yarısından sonra kapanan günde kapanış, '
          'ertesi günün saatidir.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('saatler sekme ilk açılınca istenir, dönünce yeniden istenmez', (tester) async {
      app = await openPitch(tester);
      expect(requests(), isEmpty);
      for (final tab in ['Çalışma saatleri', 'Bilgiler', 'Çalışma saatleri']) {
        await tester.tap(tester.tab(tab));
        await tester.pump();
        await tester.pumpAndSettle();
      }
      expect(requests(), ['GET $hoursPath']);
      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pump();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(find.byType(DayHoursRow), findsNWidgets(7));
    });

    testWidgets('yüklenemezse sekmede "Yeniden dene" çıkar', (tester) async {
      // Okunamayan cevap sunucu hatası sayılır.
      await open(tester, hours: const {});
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      app.fakeApi.when('GET', hoursPath, 200, workingHoursJson());
      await tester.tapText('Yeniden dene');
      expect(find.byType(DayHoursRow), findsNWidgets(7));
    });
  });

  group('FR-16: gün penceresi', () {
    testWidgets('saati girilmemiş günde açık gelir; seçilmeden kapanmaz', (tester) async {
      await open(tester, hours: noHoursJson);
      expect(shown(tester), List.filled(7, 'Seç'));
      await openDay(tester, 'Cuma');
      expect(tester.widget<SwitchRow>(find.byType(SwitchRow)).value, isTrue);
      expect(tester.widget<CheckRow>(find.byType(CheckRow)).value, isFalse);

      await tester.submit('Tamam');
      expect(find.text('Açılış ve kapanış saatini seç.'), findsOneWidget);
      expect(tester.errorOf('Açılış'), '');
      expect(tester.errorOf('Kapanış'), '');
      await tester.tapText('Bu gün açık');
      await tester.tapText('Bu gün açık');
      expect(find.text('Açılış ve kapanış saatini seç.'), findsNothing);
      await tester.submit('Tamam');
      await select(tester, 'Açılış', '00:00');
      expect(tester.errorOf('Açılış'), isNull);
      expect(find.text('Açılış ve kapanış saatini seç.'), findsOneWidget);
      await select(tester, 'Kapanış', '00:00');
      expect(find.text('Açılış ve kapanış saatini seç.'), findsNothing);
      expect(find.text('24 saat açık.'), findsOneWidget);

      await tester.submit('Tamam');
      expect(shown(tester)[4], '00:00–00:00');
      expect(changed(tester), ['Cuma']);
      expect(requests(), isEmpty);
    });

    testWidgets('kapalı günde saatlere dokunulmaz; açılınca seçilenler durur', (tester) async {
      await open(tester);
      await openDay(tester, 'Cuma');
      expect(find.text('Kapanış ertesi gün, cumartesi 02:00.'), findsOneWidget);
      await tester.tapText('Bu gün açık');
      expect(find.text('Kapanış ertesi gün, cumartesi 02:00.'), findsNothing);
      for (final field in ['Açılış', 'Kapanış']) {
        await tester.tapText(field, of: SelectField);
        expect(find.byType(OptionRow), findsNothing);
      }
      await tester.tapText('Bu gün açık');
      final pair = tester.widget<FieldPair>(find.byType(FieldPair));
      expect((pair.first as SelectField).value, '10:00');
      expect((pair.second as SelectField).value, '02:00');

      await tester.tapText('Bu gün açık');
      await tester.submit('Tamam');
      expect(shown(tester)[4], 'Kapalı');
      expect(changed(tester), ['Cuma']);
      await openDay(tester, 'Cuma');
      expect(tester.widget<SwitchRow>(find.byType(SwitchRow)).value, isFalse);
    });

    testWidgets('24 saat seçilebilir, seçili saat işaretlidir', (tester) async {
      await open(tester);
      await openDay(tester, 'Cuma');
      await tester.tapText('Kapanış', of: SelectField);
      expect(find.text('Kapanış seç'), findsOneWidget);
      final options = tester.widgetList<OptionRow>(find.byType(OptionRow)).toList();
      expect(options, hasLength(24));
      expect((options.first.text, options.last.text), ('00:00', '23:00'));
      expect(
        [
          for (final option in options)
            if (option.selected) option.text,
        ],
        ['02:00'],
      );
    });

    testWidgets('dışına dokununca hiçbir şey değişmez', (tester) async {
      await open(tester);
      await openDay(tester, 'Cuma');
      await select(tester, 'Açılış', '12:00');
      await tester.tapAt(const Offset(180, 10));
      await tester.pumpAndSettle();
      expect(changed(tester), isEmpty);
      expect(shown(tester)[4], '10:00–02:00');
    });

    testWidgets('gün eski değerine dönünce "Değişti" kalkar', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      expect(find.text('Değişti'), findsOneWidget);
      await setDay(tester, 'Cuma', '10:00', '02:00');
      expect(find.text('Değişti'), findsNothing);
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('yalnız bakılıp "Tamam" denen gün, tarih değişince yeni saatini gösterir', (
      tester,
    ) async {
      await open(
        tester,
        hours: workingHoursJson(
          upcoming: {
            '2027-01-01': weekJson({5: (12, 2)}),
          },
        ),
      );
      await openDay(tester, 'Cuma');
      await tester.submit('Tamam');
      await selectFrom(tester, 1, months: 1);
      expect(shown(tester)[4], '12:00–02:00');
      expect(changed(tester), isEmpty);
    });
  });

  group('FR-16: kaydetme', () {
    testWidgets('gövde backend\'in biçimindedir; ikinci kayıt ilkini korur', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      await selectFrom(tester, 1, months: 1);
      expect(from(tester), 'Cum 1 Ocak');
      expect(changed(tester), ['Cuma']);

      final friday = weekJson({5: (12, 2)});
      replySaved(workingHoursJson(upcoming: {'2027-01-01': friday}));
      await tester.submit('Kaydet');
      expect(requests(), ['PUT $hoursPath', 'GET $pitchPath']);
      expect(app.fakeApi.requests.first.body, {'validFrom': '2027-01-01', 'days': friday});
      expect(stripText(_saved), findsOneWidget);
      expect(boxes(tester), ["**1 Ocak 2027'de değişecek:** cuma 12:00–02:00."]);
      expect(from(tester), 'Cum 1 Ocak');
      expect(changed(tester), isEmpty);
      expect(shown(tester)[4], '12:00–02:00');
      // Kaydedilen gün, başka tarihte değişiklik olarak kalmaz.
      await selectFrom(tester, 31, months: -1);
      expect(shown(tester)[4], '10:00–02:00');
      expect(changed(tester), isEmpty);
      await selectFrom(tester, 1, months: 1);

      await setDay(tester, 'Cumartesi', '09:00', '01:00');
      final both = weekJson({5: (12, 2), 6: (9, 1)});
      replySaved(workingHoursJson(upcoming: {'2027-01-01': both}));
      app.fakeApi.requests.clear();
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests.first.body, {'validFrom': '2027-01-01', 'days': both});
      expect(boxes(tester), [
        "**1 Ocak 2027'de değişecek:** cuma 12:00–02:00, cumartesi 09:00–01:00.",
      ]);

      // Kaydedildiği için çıkış sorulmaz.
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('eski saatler girilince değişiklik geri alınır, kutusu kalkar', (tester) async {
      final friday = weekJson({5: (12, 2)});
      await open(tester, hours: workingHoursJson(upcoming: {'2027-01-01': friday}));
      expect(boxes(tester), hasLength(1));
      await selectFrom(tester, 1, months: 1);
      await setDay(tester, 'Cuma', '10:00', '02:00');
      expect(changed(tester), ['Cuma']);
      replySaved(workingHoursJson(upcoming: {'2027-01-01': weekJson()}));
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests.first.body, {'validFrom': '2027-01-01', 'days': weekJson()});
      expect(boxes(tester), isEmpty);
    });

    testWidgets('hiçbir gün değişmediyse istek gitmez, "kaydedildi" yazar', (tester) async {
      await open(tester);
      await selectFrom(tester, 1, months: 1);
      await tester.submit('Kaydet');
      expect(requests(), isEmpty);
      expect(stripText(_saved), findsOneWidget);
    });

    testWidgets('saati olmayan sahada eksik gün gönderilmez; hepsine uygulanınca gider', (
      tester,
    ) async {
      await open(
        tester,
        hours: noHoursJson,
        pitch: {'status': 'HOURS_MISSING', 'hoursMissing': true},
      );
      await setDay(tester, 'Cuma', '12:00', '02:00');
      await tester.submit('Kaydet');
      expect(requests(), isEmpty);
      expect(find.text(_missingDays), findsOneWidget);

      await setDay(tester, 'Salı', '10:00', '02:00', everyDay: true);
      expect(find.text(_missingDays), findsNothing);
      expect(shown(tester), List.filled(7, '10:00–02:00'));
      expect(changed(tester), _days);

      replySaved(workingHoursJson());
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests.first.body, {'validFrom': null, 'days': weekJson()});
      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      expect(find.text('Oyuncular sahayı görür ve saat ayırabilir.'), findsOneWidget);
    });

    testWidgets('kapalı gün null gider', (tester) async {
      await open(tester);
      await openDay(tester, 'Pazar');
      await tester.tapText('Bu gün açık');
      await tester.submit('Tamam');
      replySaved(workingHoursJson(current: weekJson({7: null})));
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests.first.body, {
        'validFrom': null,
        'days': weekJson({7: null}),
      });
      expect(shown(tester)[6], 'Kapalı');
    });

    testWidgets('sürerken geri tuşu, sekmeler, günler ve tarih çalışmaz', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      final held = app.fakeApi.hold();
      await tester.submit('Kaydet', settle: false);
      await tester.pumpBusy();

      await tester.binding.handlePopRoute();
      await tester.pumpBusy();
      expect(find.text(_leaveTitle), findsNothing);
      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpBusy();
      expect(find.text(_leaveTitle), findsNothing);
      await tester.tap(find.widgetWithText(DayHoursRow, 'Salı'));
      await tester.pumpBusy();
      expect(find.byType(SwitchRow), findsNothing);
      await tester.tap(find.widgetWithText(SelectField, _fromLabel));
      await tester.pumpBusy();
      expect(find.byType(MonthCalendar), findsNothing);
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 1);
      expect(app.location, '/my-pitches/9?tab=hours');

      app.fakeApi.reply(200, pitchDetailJson());
      held.reply(200, workingHoursJson(current: weekJson({5: (12, 2)})));
      await tester.pumpAndSettle();
      expect(stripText(_saved), findsOneWidget);
    });

    testWidgets('bağlantı kopunca gün kalır, "Yeniden dene" aynı isteği gönderir', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      app.fakeApi.offline();
      await tester.submit('Kaydet');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(changed(tester), ['Cuma']);
      replySaved(workingHoursJson(current: weekJson({5: (12, 2)})));
      await tester.tapText('Yeniden dene');
      expect(requests(), ['PUT $hoursPath', 'PUT $hoursPath', 'GET $pitchPath']);
      expect(app.fakeApi.requests[1].body, app.fakeApi.requests[0].body);
      expect(stripText(_saved), findsOneWidget);
    });

    testWidgets('fotoğraf yüklenirken kaydedilince saha, yükleme bitince yenilenir', (
      tester,
    ) async {
      final realPick = PhotoPicker.pick;
      addTearDown(() => PhotoPicker.pick = realPick);
      PhotoPicker.pick = () async => Uint8List.fromList([0xFF, 0xD8]);
      final realPrepare = PhotoPicker.prepare;
      addTearDown(() => PhotoPicker.prepare = realPrepare);
      PhotoPicker.prepare = (photo) async => photo;

      app = await openPitch(tester, pitch: {'status': 'HOURS_MISSING', 'hoursMissing': true});
      app.fakeApi.when('GET', hoursPath, 200, noHoursJson);
      final upload = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpAndSettle();
      await setDay(tester, 'Cuma', '10:00', '02:00', everyDay: true);
      app.fakeApi.reply(200, workingHoursJson());
      await tester.submit('Kaydet');
      expect(requests(), ['POST $pitchPath/photos', 'GET $hoursPath', 'PUT $hoursPath']);

      app.fakeApi.reply(
        200,
        pitchDetailJson({
          'photoIds': [31, 28, 40],
        }),
      );
      upload.reply(200, [31, 28, 40]);
      await tester.pumpAndSettle();
      expect(requests().last, 'GET $pitchPath');
      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      expect(find.text('Oyuncular sahayı görür ve saat ayırabilir.'), findsOneWidget);
    });
  });

  group('FR-16: başlangıç tarihi', () {
    testWidgets('liste seçilen günde geçerli saatlere geçer, değiştirilen gün kalır', (
      tester,
    ) async {
      await open(
        tester,
        hours: workingHoursJson(
          upcoming: {
            '2027-01-01': weekJson({5: (12, 2)}),
            '2027-01-20': weekJson({5: (14, 2)}),
          },
        ),
      );
      await setDay(tester, 'Salı', '08:00', '01:00');
      for (final (day, months, friday) in const [
        (31, 0, '10:00–02:00'),
        (19, 1, '12:00–02:00'),
        (20, 0, '14:00–02:00'),
      ]) {
        await selectFrom(tester, day, months: months);
        expect(shown(tester)[4], friday, reason: '$day');
        expect(shown(tester)[1], '08:00–01:00');
        expect(changed(tester), ['Salı']);
      }
    });

    testWidgets('dünkü güne dokunulmaz; bugün null gider', (tester) async {
      await open(tester);
      await openCalendar(tester);
      expect(find.text('Başlangıç tarihi'), findsOneWidget);
      await tester.tap(find.text('23'));
      await tester.pumpAndSettle();
      expect(find.byType(MonthCalendar), findsOneWidget);
      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      expect(find.byType(MonthCalendar), findsNothing);
      expect(from(tester), 'Cum 25 Aralık');

      await selectFrom(tester, 24);
      expect(from(tester), 'Bugün');
      await setDay(tester, 'Cuma', '12:00', '02:00');
      replySaved(workingHoursJson(current: weekJson({5: (12, 2)})));
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests.first.body, containsPair('validFrom', null));
    });

    testWidgets('geçmişte kaldıysa alanın altında yazar, tarih seçilince kalkar', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      await selectFrom(tester, 25);
      app.fakeApi.error(
        'START_DATE_PAST',
        fields: {'validFrom': 'Bugün veya sonraki bir gün seç.'},
      );
      await tester.submit('Kaydet');
      expect(tester.errorOf(_fromLabel), 'Bugün veya sonraki bir gün seç.');
      expect(find.byType(SnackBar), findsNothing);
      await setDay(tester, 'Salı', '12:00', '02:00');
      expect(tester.errorOf(_fromLabel), isNotNull);
      await selectFrom(tester, 26);
      expect(tester.errorOf(_fromLabel), isNull);
    });
  });

  group('FR-16: ertesi güne taşan kapanış', () {
    const text = "Cuma, cumartesi 11:00'de kapanıyor ama cumartesi 10:00'da açılıyor.";

    Future<void> submitOverlap(WidgetTester tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '11:00');
      app.fakeApi.reply(422, {'status': 422, 'code': 'HOURS_OVERLAP', 'dayOfWeek': 5});
      await tester.submit('Kaydet');
      expect(find.text(text), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(changed(tester), ['Cuma']);
    }

    testWidgets('günlerin altında yazar, gün değişince kalkar', (tester) async {
      await submitOverlap(tester);
      expect(
        tester.getTopLeft(find.text(text)).dy,
        greaterThan(tester.getBottomLeft(find.widgetWithText(DayHoursRow, 'Pazar')).dy),
      );
      await setDay(tester, 'Cumartesi', '12:00', '02:00');
      expect(find.text(text), findsNothing);
    });

    testWidgets('tarih değişince de kalkar', (tester) async {
      await submitOverlap(tester);
      await selectFrom(tester, 25);
      expect(find.text(text), findsNothing);
    });

    testWidgets('gün bilgisi gelmezse genel hata şeridi çıkar', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '11:00');
      app.fakeApi.error('HOURS_OVERLAP');
      await tester.submit('Kaydet');
      expect(stripText('Bir sorun oluştu.'), findsOneWidget);
    });
  });

  testWidgets('FR-21: çakışan kayıtlar gösterilir; dönünce değiştirilen gün kalır', (tester) async {
    await open(tester);
    await setDay(tester, 'Cuma', '12:00', '02:00');
    app.fakeApi.reply(409, {
      'status': 409,
      'code': 'PITCH_HAS_BOOKINGS',
      'conflicts': conflictsJson,
    });
    await tester.submit('Kaydet');
    expect(find.text('Çalışma saatleri değiştirilemedi'), findsOneWidget);
    expect(
      find.text(
        'Yeni saatlerin dışında kalan 2 kayıt var. Önce bunlar iptal edilmeli veya bitmeli:',
      ),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.byType(RecordRow).last);
    await tester.pumpAndSettle();
    expect(app.location, '/bookings/84');

    app.fakeApi
      ..requests.clear()
      ..when('GET', hoursPath, 200, workingHoursJson(current: weekJson({2: (8, 1)})))
      ..reply(200, pitchDetailJson());
    await app.back(tester);
    expect(requests(), ['GET $pitchPath', 'GET $hoursPath']);
    expect(shown(tester)[4], '12:00–02:00');
    expect(shown(tester)[1], '08:00–01:00');
    expect(changed(tester), ['Cuma']);
  });

  group('çıkış onayı', () {
    testWidgets('yalnız tarih seçilmişken sorulmaz', (tester) async {
      await open(tester);
      await selectFrom(tester, 25);
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('değişen gün varken sorulur; çıkınca değişiklik silinir', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      await app.back(tester);
      expect(find.text(_leaveTitle), findsOneWidget);
      expect(find.text('Çalışma saatlerinde yaptığın değişiklik silinir.'), findsOneWidget);
      await tester.tapText('Düzenlemeye devam et');
      expect(changed(tester), ['Cuma']);

      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      await tester.submit('Kaydetmeden çık');
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpAndSettle();
      expect(changed(tester), isEmpty);
    });

    testWidgets('yenilenen saat değiştirilene eşitlenirse sorulmaz', (tester) async {
      await open(tester);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      app.router.router.push(AppRoutes.pitchReviews(9));
      await tester.pumpAndSettle();
      app.fakeApi
        ..when('GET', hoursPath, 200, workingHoursJson(current: weekJson({5: (12, 2)})))
        ..reply(200, pitchDetailJson());
      await app.back(tester);
      expect(changed(tester), isEmpty);
      await app.back(tester);
      expect(find.text(_leaveTitle), findsNothing);
      expect(app.location, AppRoutes.calendar);
    });
  });

  group('FR-70: sahip askıya alınırsa', () {
    Future<void> expectSuspended(WidgetTester tester) async {
      for (final tab in ['Çalışma saatleri', 'Bilgiler']) {
        await tester.tap(tester.tab(tab));
        await tester.pumpAndSettle();
        expect(find.byType(OwnerSuspendedView), findsOneWidget, reason: tab);
      }
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Yeniden dene'), findsNothing);
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    }

    testWidgets('saatler yüklenirken iki sekmede de askı görünümü durur', (tester) async {
      app = await openPitch(tester, visitor: Visitor.employee);
      app.fakeApi.when('GET', hoursPath, 403, {'status': 403, 'code': 'OWNER_SUSPENDED'});
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpAndSettle();
      await expectSuspended(tester);
    });

    testWidgets('kaydederken iki sekmede de askı görünümü durur', (tester) async {
      await open(tester, visitor: Visitor.employee);
      await setDay(tester, 'Cuma', '12:00', '02:00');
      app.fakeApi.error('OWNER_SUSPENDED', status: 403);
      await tester.submit('Kaydet');
      await expectSuspended(tester);
    });
  });
}
