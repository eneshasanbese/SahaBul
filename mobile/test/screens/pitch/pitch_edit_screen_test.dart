import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/cards/status_card.dart';
import 'package:sahabul/widgets/fields/field_box.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';
import 'package:sahabul/widgets/fields/switch_row.dart';
import 'package:sahabul/widgets/pitch/owner_suspended_view.dart';
import 'package:sahabul/widgets/pitch/photo_grid.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/inner_header.dart';

import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart';
import '../../support/screen.dart';
import '../../support/test_app.dart';

const _leaveTitle = 'Kaydetmeden çıkılsın mı?';
const _unpublishTitle = 'Saha yayından kaldırılsın mı?';

void main() {
  AppTabs tabs(WidgetTester tester) => tester.widget(find.byType(AppTabs));
  String title(WidgetTester tester) => tester.widget<InnerHeader>(find.byType(InnerHeader)).title;
  int photoCount(WidgetTester tester) =>
      tester.widget<PhotoGrid>(find.byType(PhotoGrid)).photoUrls.length;

  testWidgets('sahanın kayıtlı bilgileri görünür', (tester) async {
    await openPitch(tester);
    expect(title(tester), 'A Sahası');
    expect(tabs(tester).labels, ['Bilgiler', 'Çalışma saatleri', 'Fiyatlar']);
    expect(tabs(tester).selected, 0);
    expect(tester.textOf('Saha adı'), 'A Sahası');
    expect(tester.textOf('Açıklama (isteğe bağlı)'), 'Sentetik çim.');
    expect(tester.widget<SegmentedPicker>(find.byType(SegmentedPicker)).selected, 0);
    expect(tester.widget<SelectField>(find.byType(SelectField)).value, "7'ye 7");
    expect(tester.widgetList<SwitchRow>(find.byType(SwitchRow)).map((row) => row.value), [
      true,
      false,
    ]);
    expect(find.text('2/5'), findsOneWidget);
    expect(photoCount(tester), 2);
  });

  testWidgets('yüklenirken başlık "Saha düzenle", altında dört alanın iskeleti', (tester) async {
    setScreen(tester, const Size(360, 1400));
    final app = TestApp(screens: screenBuilders);
    await app.pump(tester);
    await app.logIn(tester, Visitor.owner);
    final held = app.fakeApi.hold();
    app.router.router.push('/my-pitches/9');
    await tester.pumpBusy();
    expect(title(tester), 'Saha düzenle');
    expect(find.byType(SkeletonBox), findsNWidgets(8));

    held.offline();
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
    app.fakeApi.reply(200, pitchDetailJson());
    await tester.tapText('Yeniden dene');
    expect(title(tester), 'A Sahası');
  });

  testWidgets('Yorumlar satırı puanı yazar ve sahanın yorumlarını açar', (tester) async {
    final app = await openPitch(tester, pitch: {'reviewCount': 1238});
    expect(find.text('4,6 · 1.238 yorum'), findsOneWidget);
    await tester.tapText('Yorumlar');
    expect(app.location, AppRoutes.pitchReviews(9));
  });

  testWidgets('yorumu olmayan sahada "Henüz puan yok" yazar', (tester) async {
    await openPitch(tester, pitch: {'averageRating': null, 'reviewCount': 0});
    expect(find.text('Henüz puan yok'), findsOneWidget);
  });

  group('FR-17: yayın durumu', () {
    for (final (status, hours, prices, text) in const [
      ('PUBLISHED', false, false, 'Oyuncular sahayı görür ve saat ayırabilir.'),
      ('HOURS_MISSING', true, false, 'Çalışma saatleri girilmeden oyuncular saat ayıramaz.'),
      (
        'HOURS_MISSING',
        true,
        true,
        'Çalışma saatleri ve fiyatlar girilmeden oyuncular sahayı görmez.',
      ),
      ('PRICES_MISSING', false, true, 'Fiyatlar girilmeden oyuncular sahayı görmez.'),
      ('UNPUBLISHED', false, false, 'Oyuncular sahayı görmez. Fiyatlar ve çalışma saatleri tamam.'),
      ('UNPUBLISHED', true, false, 'Oyuncular sahayı görmez. Eksik: çalışma saatleri.'),
      ('UNPUBLISHED', false, true, 'Oyuncular sahayı görmez. Eksik: fiyatlar.'),
      ('UNPUBLISHED', true, true, 'Oyuncular sahayı görmez. Eksik: fiyatlar, çalışma saatleri.'),
    ]) {
      testWidgets('$status, saat eksik: $hours, fiyat eksik: $prices', (tester) async {
        await openPitch(
          tester,
          pitch: {'status': status, 'hoursMissing': hours, 'pricesMissing': prices},
        );
        expect(find.descendant(of: find.byType(StatusCard), matching: find.text(text)), findsOne);
        final row = tester.widget<AppRow>(
          find.descendant(of: find.byType(StatusCard), matching: find.byType(AppRow)),
        );
        expect(
          (row.text, row.icon, row.kind),
          status == 'UNPUBLISHED'
              ? ('Yayına al', LucideIcons.eye, AppRowKind.link)
              : ('Yayından kaldır', LucideIcons.eyeOff, AppRowKind.danger),
        );
      });
    }

    testWidgets('yayına alma sormaz; sürerken ikinci istek gitmez', (tester) async {
      final app = await openPitch(tester, pitch: {'status': 'UNPUBLISHED'});
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Yayına al'));
      await tester.pumpBusy();
      expect(tester.widget<AppRow>(find.widgetWithText(AppRow, 'Yayına al')).busy, isTrue);
      await tester.tap(find.text('Yayına al'), warnIfMissed: false);
      await tester.pumpBusy();
      expect('${app.fakeApi.requests.single}', 'POST $pitchPath/publish');

      held.reply(200, pitchDetailJson({'photoIds': <int>[]}));
      await tester.pumpAndSettle();
      expect(find.text('Yayından kaldır'), findsOneWidget);
      expect(photoCount(tester), 2);
    });

    testWidgets('yayına alma düşerse şerit çıkar, "Yeniden dene" yeniden gönderir', (tester) async {
      final app = await openPitch(tester, pitch: {'status': 'UNPUBLISHED'});
      app.fakeApi.offline();
      await tester.tapText('Yayına al');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      app.fakeApi.reply(200, pitchDetailJson());
      await tester.tapText('Yeniden dene');
      expect(find.text('Yayından kaldır'), findsOneWidget);
      expect(app.fakeApi.requests, hasLength(2));
    });

    testWidgets('yayından kaldırma onay ister; hata pencerede yazar', (tester) async {
      final app = await openPitch(tester);
      await tester.tapText('Yayından kaldır');
      expect(find.text(_unpublishTitle), findsOneWidget);
      expect(
        find.text(
          'Oyuncular sahayı göremez ve saat ayıramaz, telefon rezervasyonu da girilemez. '
          'Takvim, yorumlar ve bilgiler silinmez.',
        ),
        findsOneWidget,
      );
      await tester.tapText('Vazgeç');
      expect(app.fakeApi.requests, isEmpty);

      await tester.tapText('Yayından kaldır');
      app.fakeApi.offline();
      await tester.submit('Yayından kaldır');
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      app.fakeApi.reply(200, pitchDetailJson({'status': 'UNPUBLISHED'}));
      await tester.submit('Yayından kaldır');
      expect(find.text(_unpublishTitle), findsNothing);
      expect(find.text('Yayına al'), findsOneWidget);
      expect('${app.fakeApi.requests.last}', 'POST $pitchPath/unpublish');
    });

    testWidgets('FR-21: çakışan kayıtlar gösterilir, rezervasyona gidilir', (tester) async {
      final app = await openPitch(tester);
      await tester.tapText('Yayından kaldır');
      app.fakeApi.reply(409, {
        'status': 409,
        'code': 'PITCH_HAS_BOOKINGS',
        'conflicts': conflictsJson,
      });
      await tester.submit('Yayından kaldır');

      expect(find.text(_unpublishTitle), findsNothing);
      expect(find.text('Saha yayından kaldırılamadı'), findsOneWidget);
      expect(
        find.text('Bu sahada 2 kayıt var. Önce bunlar iptal edilmeli veya bitmeli:'),
        findsOneWidget,
      );
      expect(find.byType(RecordRow), findsNWidgets(2));
      expect(find.textContaining('20:00'), findsOneWidget);
      expect(find.text("Ödeme bekliyor · En geç 18:07'de boşalır"), findsOneWidget);
      expect(find.textContaining('Örnek Müşteri · Telefon'), findsOneWidget);

      await tester.tap(find.byType(RecordRow).first, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Saha yayından kaldırılamadı'), findsOneWidget);

      await tester.tap(find.byType(RecordRow).last);
      await tester.pumpAndSettle();
      expect(app.location, '/bookings/84');

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pitchDetailJson({'name': 'Yeni Ad'}));
      await app.back(tester);
      expect('${app.fakeApi.requests.single}', 'GET $pitchPath');
      expect(title(tester), 'Yeni Ad');
      expect(tester.textOf('Saha adı'), 'Yeni Ad');
    });
  });

  group('kaydetme', () {
    testWidgets('yalnız bilgileri gönderir; başarıda şerit çıkar, fotoğraflar kalır', (
      tester,
    ) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      app.fakeApi.reply(200, pitchDetailJson({'name': 'B Sahası', 'photoIds': <int>[]}));
      await tester.submit('Kaydet');

      expect('${app.fakeApi.requests.single}', 'PUT $pitchPath');
      expect(app.fakeApi.requests.single.body, {
        'name': 'B Sahası',
        'description': 'Sentetik çim.',
        'covered': true,
        'playersPerSide': 7,
        'hasShower': true,
        'hasParking': false,
      });
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
      expect(title(tester), 'B Sahası');
      expect(photoCount(tester), 2);

      // Kaydedildiği için çıkış sorulmaz.
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('sürerken geri tuşu ve sekmeler çalışmaz', (tester) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      final held = app.fakeApi.hold();
      await tester.submit('Kaydet', settle: false);
      await tester.pumpBusy();

      await tester.binding.handlePopRoute();
      await tester.pumpBusy();
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpBusy();
      expect(app.location, '/my-pitches/9');
      expect(tabs(tester).selected, 0);
      expect(find.text(_leaveTitle), findsNothing);

      held.reply(200, pitchDetailJson({'name': 'B Sahası'}));
      await tester.pumpAndSettle();
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
    });

    testWidgets('düşerse yazılan kalır, şerit çıkar', (tester) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      app.fakeApi.offline();
      await tester.submit('Kaydet');
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);
      expect(tester.textOf('Saha adı'), 'B Sahası');
      app.fakeApi.reply(200, pitchDetailJson({'name': 'B Sahası'}));
      await tester.tapText('Yeniden dene');
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
    });

    testWidgets('boş ad gönderilmez', (tester) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', '  ');
      await tester.submit('Kaydet');
      expect(app.fakeApi.requests, isEmpty);
      expect(tester.errorOf('Saha adı'), 'Saha adını yaz.');
    });
  });

  group('çıkış onayı', () {
    testWidgets('değişiklik varken sekme değiştirmek sorar', (tester) async {
      await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      await tester.pumpAndSettle();
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpAndSettle();
      expect(find.text(_leaveTitle), findsOneWidget);
      expect(find.text('Bilgilerde yaptığın değişiklik silinir.'), findsOneWidget);
      await tester.tapText('Düzenlemeye devam et');
      expect(tabs(tester).selected, 0);
      expect(tester.textOf('Saha adı'), 'B Sahası');

      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpAndSettle();
      await tester.submit('Kaydetmeden çık');
      expect(tabs(tester).selected, 1);

      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      expect(find.text(_leaveTitle), findsNothing);
      expect(tester.textOf('Saha adı'), 'A Sahası');
    });

    testWidgets('yazısı seçili sekmeninkidir', (tester) async {
      final app = await openPitch(tester, tab: 'hours');
      await tester.tap(tester.tab('Bilgiler'));
      await tester.pumpAndSettle();
      await tester.enter('Saha adı', 'B Sahası');
      await tester.pumpAndSettle();
      await app.back(tester);
      expect(find.text('Bilgilerde yaptığın değişiklik silinir.'), findsOneWidget);
    });

    testWidgets('değişiklik yokken sorulmaz', (tester) async {
      final app = await openPitch(tester);
      await tester.tap(tester.tab('Fiyatlar'));
      await tester.pumpAndSettle();
      expect(tabs(tester).selected, 2);
      await app.back(tester);
      expect(app.location, AppRoutes.calendar);
    });

    testWidgets('geri simgesi de sorar', (tester) async {
      final app = await openPitch(tester);
      await tester.tap(find.text('Otopark var'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.text(_leaveTitle), findsOneWidget);
      await tester.submit('Kaydetmeden çık');
      expect(app.location, AppRoutes.calendar);
    });
  });

  testWidgets('arkada yenilenince kaydedilmemiş ad kalır', (tester) async {
    final app = await openPitch(tester);
    await tester.enter('Saha adı', 'B Sahası');
    app.fakeApi.reply(200, pitchDetailJson({'name': 'C Sahası', 'photoIds': <int>[]}));
    await tester.tapText('Yorumlar');
    await app.back(tester);
    expect(title(tester), 'C Sahası');
    expect(tester.textOf('Saha adı'), 'B Sahası');
    expect(photoCount(tester), 0);
  });

  testWidgets('kayıtlı bilgi yenilemeyle yazılana eşitlenirse çıkış sorulmaz', (tester) async {
    final app = await openPitch(tester);
    await tester.enter('Saha adı', 'B Sahası');
    app.fakeApi.reply(200, pitchDetailJson({'name': 'B Sahası'}));
    await tester.tapText('Yorumlar');
    await app.back(tester);
    await app.back(tester);
    expect(find.text(_leaveTitle), findsNothing);
    expect(app.location, AppRoutes.calendar);
  });

  group('adresteki sekme', () {
    for (final (visitor, tab, selected) in const [
      (Visitor.owner, 'hours', 1),
      (Visitor.owner, 'prices', 2),
      (Visitor.owner, 'baska', 0),
      (Visitor.employee, 'hours', 1),
      (Visitor.employee, 'prices', 0),
    ]) {
      testWidgets('FR-10: ${visitor.name}, tab=$tab', (tester) async {
        await openPitch(tester, visitor: visitor, tab: tab);
        expect(tabs(tester).selected, selected);
      });
    }
  });

  testWidgets('FR-10: çalışan yayın kartını ve Fiyatlar sekmesini görmez', (tester) async {
    await openPitch(tester, visitor: Visitor.employee);
    expect(tabs(tester).labels, ['Bilgiler', 'Çalışma saatleri']);
    expect(find.byType(StatusCard), findsNothing);
    expect(find.text('Yayından kaldır'), findsNothing);
    expect(find.byType(FieldBox), findsWidgets);
  });

  testWidgets('FR-70: çalışan kaydederken sahip askıya alınırsa askı görünümü açılır', (
    tester,
  ) async {
    final app = await openPitch(tester, visitor: Visitor.employee);
    await tester.enter('Saha adı', 'B Sahası');
    await tester.pumpAndSettle();
    app.fakeApi.error('OWNER_SUSPENDED', status: 403);
    await tester.submit('Kaydet');
    expect(find.byType(OwnerSuspendedView), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Yeniden dene'), findsNothing);

    // Kaydedilmemiş bilgi kayboldu; çıkış sorulmaz.
    await app.back(tester);
    expect(app.location, AppRoutes.calendar);
  });
}
