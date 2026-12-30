import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/fields/switch_row.dart';
import 'package:sahabul/widgets/pitch/day_hours_row.dart';
import 'package:sahabul/widgets/sheets/option_row.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';

import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';
import '../../support/working_hours_json.dart';

const _path = '/api/business/pitches';

/// Eklenen sahanın Saha düzenle ekranı açılırken giden istekler.
const _opened = ['GET $_path/9', 'GET $_path/9/working-hours'];

void main() {
  late TestApp app;

  /// Sahalar'dan "Saha ekle" ile açar. Ekran açılırken var olan sahaları ister;
  /// [known] `null` ise bu istek düşer.
  Future<void> open(
    WidgetTester tester, {
    List<Map<String, dynamic>>? known = const [],
    Size size = const Size(360, 1000),
  }) async {
    setScreen(tester, size);
    app = TestApp(screens: screenBuilders);
    app.fakeApi.when('GET', '$_path/9/working-hours', 200, noHoursJson);
    await app.pump(tester);
    await app.logIn(tester, Visitor.owner);
    app.fakeApi.reply(200, []);
    await app.go(tester, AppRoutes.myPitches);
    known == null ? app.fakeApi.offline() : app.fakeApi.reply(200, known);
    await tester.tap(find.text('Saha ekle'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.newPitch);
    app.fakeApi.requests.clear();
  }

  Future<void> selectPlayers(WidgetTester tester, String label) async {
    await tester.tap(find.byType(SelectField));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OptionRow, label));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enter('Saha adı', ' A Sahası ');
    await selectPlayers(tester, "7'ye 7");
  }

  List<String> requests() => [for (final request in app.fakeApi.requests) '$request'];

  testWidgets('FR-15: form boş, kapalı saha seçili ve anahtarlar kapalı gelir', (tester) async {
    await open(tester);
    expect(
      find.text('Önce bilgileri kaydet. Fotoğraf, çalışma saati ve fiyatları sonra eklersin.'),
      findsOneWidget,
    );
    expect(find.byType(AppTabs), findsNothing);
    expect(tester.textOf('Saha adı'), isEmpty);
    expect(tester.textOf('Açıklama (isteğe bağlı)'), isEmpty);
    expect(find.text('0/1000'), findsOneWidget);
    final type = tester.widget<SegmentedPicker>(find.byType(SegmentedPicker));
    expect(type.options, ['Kapalı saha', 'Açık saha']);
    expect(type.selected, 0);
    expect(tester.widget<SelectField>(find.byType(SelectField)).value, isNull);
    expect(
      tester.widgetList<SwitchRow>(find.byType(SwitchRow)).map((row) => (row.text, row.value)),
      [('Duş var', false), ('Otopark var', false)],
    );
  });

  testWidgets('boş form istek göndermez, iki hata yazar; düzeltilen alanın hatası kalkar', (
    tester,
  ) async {
    await open(tester);
    await tester.submit('Sahayı ekle');
    expect(app.fakeApi.requests, isEmpty);
    expect(tester.errorOf('Saha adı'), 'Saha adını yaz.');
    expect(tester.errorOf('Kaça kaç'), 'Kaça kaç oynandığını seç.');

    await fill(tester);
    expect(tester.errorOf('Saha adı'), isNull);
    expect(tester.errorOf('Kaça kaç'), isNull);

    await tester.enter('Saha adı', 'a' * 101);
    await tester.submit('Sahayı ekle');
    expect(app.fakeApi.requests, isEmpty);
    expect(tester.errorOf('Saha adı'), 'Saha adı en çok 100 karakter olabilir.');
  });

  testWidgets('sayfa ilk hatalı alana kayar', (tester) async {
    await open(tester, size: const Size(320, 480));
    await tester.enter('Saha adı', 'A');
    await tester.dragUntilVisible(
      tester.button('Sahayı ekle'),
      find.byType(CustomScrollView),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.enter('Saha adı', '');
    await tester.submit('Sahayı ekle');
    expect(tester.getTopLeft(find.text('Saha adı')).dy, inInclusiveRange(40, 440));
  });

  testWidgets('gövde backend\'in biçimindedir; başarıda Çalışma saatleri açılır', (tester) async {
    await open(tester);
    await fill(tester);
    await tester.enter('Açıklama (isteğe bağlı)', ' Sentetik çim. ');
    await tester.tap(find.text('Açık saha'));
    await tester.tap(find.text('Duş var'));
    await tester.pumpAndSettle();
    app.fakeApi
      ..reply(201, pitchDetailJson({'status': 'UNPUBLISHED'}))
      ..reply(200, pitchDetailJson({'status': 'UNPUBLISHED'}));
    await tester.submit('Sahayı ekle');

    expect(requests(), ['POST $_path', ..._opened]);
    expect(app.fakeApi.requests.first.body, {
      'name': 'A Sahası',
      'description': 'Sentetik çim.',
      'covered': false,
      'playersPerSide': 7,
      'hasShower': true,
      'hasParking': false,
    });
    expect(app.location, '/my-pitches/9?tab=hours');
    expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 1);
    expect(find.byType(DayHoursRow), findsNWidgets(7));

    app.fakeApi.reply(200, []);
    await app.back(tester);
    expect(app.location, AppRoutes.myPitches);
  });

  testWidgets('boş açıklama null gider', (tester) async {
    await open(tester);
    await fill(tester);
    app.fakeApi
      ..reply(201, pitchDetailJson())
      ..reply(200, pitchDetailJson());
    await tester.submit('Sahayı ekle');
    expect(app.fakeApi.requests.first.body, containsPair('description', null));
  });

  testWidgets('kaça kaç penceresinde yedi seçenek vardır, arama yoktur', (tester) async {
    await open(tester);
    await tester.tap(find.byType(SelectField));
    await tester.pumpAndSettle();
    expect(find.text('Kaça kaç seç'), findsOneWidget);
    expect(find.byType(OptionRow), findsNWidgets(7));
    expect(find.byIcon(LucideIcons.search), findsNothing);

    await tester.tap(find.widgetWithText(OptionRow, "8'e 8"));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SelectField));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<OptionRow>(find.byType(OptionRow))
          .where((option) => option.selected)
          .map((option) => option.text),
      ["8'e 8"],
    );
  });

  group('cevabı gelmeyen eklemeden sonra "Yeniden dene"', () {
    Future<void> failAndRetry(WidgetTester tester, void Function() answers) async {
      await fill(tester);
      app.fakeApi.offline();
      await tester.submit('Sahayı ekle');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(app.location, AppRoutes.newPitch);
      app.fakeApi.requests.clear();
      answers();
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
    }

    testWidgets('saha eklenmişse ikinci POST gitmez', (tester) async {
      await open(tester, known: [pitchSummaryJson(4)]);
      await failAndRetry(
        tester,
        () => app.fakeApi
          // Aynı adlı eski saha yeni saha sanılmaz.
          ..reply(200, [pitchSummaryJson(4), pitchSummaryJson(9)])
          ..reply(200, pitchDetailJson()),
      );
      expect(requests(), ['GET $_path', ..._opened]);
      expect(app.location, '/my-pitches/9?tab=hours');
    });

    testWidgets('saha eklenmemişse POST gider', (tester) async {
      await open(tester, known: [pitchSummaryJson(4)]);
      await failAndRetry(
        tester,
        () => app.fakeApi
          ..reply(200, [
            pitchSummaryJson(4),
            pitchSummaryJson(5, {'name': 'Başka'}),
          ])
          ..reply(201, pitchDetailJson())
          ..reply(200, pitchDetailJson()),
      );
      expect(requests(), ['GET $_path', 'POST $_path', ..._opened]);
    });

    testWidgets('sunucu hatasında da önce listeye bakılır', (tester) async {
      await open(tester);
      await fill(tester);
      app.fakeApi.reply(500);
      await tester.submit('Sahayı ekle');
      app.fakeApi.requests.clear();
      app.fakeApi
        ..reply(200, [pitchSummaryJson(9)])
        ..reply(200, pitchDetailJson());
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(requests(), ['GET $_path', ..._opened]);
    });

    testWidgets('ilk liste gelmediyse bakılmaz', (tester) async {
      await open(tester, known: null);
      await failAndRetry(
        tester,
        () => app.fakeApi
          ..reply(201, pitchDetailJson())
          ..reply(200, pitchDetailJson()),
      );
      expect(requests(), ['POST $_path', ..._opened]);
    });

    testWidgets('liste gelmezse saha eklenmez, yeniden denenir', (tester) async {
      await open(tester);
      await failAndRetry(tester, () => app.fakeApi.offline());
      expect(requests(), ['GET $_path']);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
    });

    testWidgets('backend reddettiyse listeye bakılmaz', (tester) async {
      await open(tester);
      await fill(tester);
      app.fakeApi.error('VALIDATION_ERROR', status: 400, fields: {'name': 'Bu ad kullanılamaz.'});
      await tester.submit('Sahayı ekle');
      expect(tester.errorOf('Saha adı'), 'Bu ad kullanılamaz.');
      app.fakeApi.requests.clear();
      app.fakeApi
        ..reply(201, pitchDetailJson())
        ..reply(200, pitchDetailJson());
      await tester.submit('Sahayı ekle');
      expect(requests(), ['POST $_path', ..._opened]);
    });
  });

  testWidgets('yazılmış bilgi varken geri tuşu onay açar', (tester) async {
    await open(tester);
    await tester.enter('Saha adı', 'A');
    await tester.pumpAndSettle();
    await app.back(tester);
    expect(find.text('Kaydetmeden çıkılsın mı?'), findsOneWidget);
    expect(find.text('Yazdığın bilgiler silinir.'), findsOneWidget);
    await tester.tap(find.text('Düzenlemeye devam et'));
    await tester.pumpAndSettle();
    expect(tester.textOf('Saha adı'), 'A');

    await tester.enter('Saha adı', '');
    await tester.pumpAndSettle();
    app.fakeApi.reply(200, []);
    await app.back(tester);
    expect(app.location, AppRoutes.myPitches);
  });

  for (final (field, change) in <(String, Future<void> Function(WidgetTester))>[
    ('saha türü', (tester) => tester.tap(find.text('Açık saha'))),
    ('duş', (tester) => tester.tap(find.text('Duş var'))),
    ('otopark', (tester) => tester.tap(find.text('Otopark var'))),
  ]) {
    testWidgets('yalnız $field değişince de çıkışta sorulur', (tester) async {
      await open(tester);
      await change(tester);
      await tester.pumpAndSettle();
      await app.back(tester);
      expect(find.text('Kaydetmeden çıkılsın mı?'), findsOneWidget);
    });
  }

  testWidgets('istek sürerken geri tuşu çalışmaz, ikinci istek gitmez', (tester) async {
    await open(tester);
    await fill(tester);
    final held = app.fakeApi.hold();
    await tester.submit('Sahayı ekle', settle: false);
    await tester.pump();
    expect(tester.isBusy('Sahayı ekle'), isTrue);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(app.location, AppRoutes.newPitch);
    expect(find.text('Kaydetmeden çıkılsın mı?'), findsNothing);
    await tester.submit('Sahayı ekle', settle: false);
    expect(requests(), ['POST $_path']);

    app.fakeApi.reply(200, pitchDetailJson());
    held.reply(201, pitchDetailJson());
    await tester.pumpAndSettle();
    expect(app.location, '/my-pitches/9?tab=hours');
  });
}
