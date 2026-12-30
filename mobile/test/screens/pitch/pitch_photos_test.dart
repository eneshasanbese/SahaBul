import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/services/photo_picker.dart';
import 'package:sahabul/widgets/cards/app_photo.dart';
import 'package:sahabul/widgets/pitch/owner_suspended_view.dart';
import 'package:sahabul/widgets/pitch/photo_grid.dart';
import 'package:sahabul/widgets/sheets/sheet_frame.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/body_text.dart';

import '../../support/fake_api.dart';
import '../../support/form_tester.dart';
import '../../support/pitch_json.dart';
import '../../support/pitch_screen.dart';
import '../../support/test_app.dart';

const _unreadable = 'Bu fotoğraf açılamadı. Başka bir fotoğraf seç.';

void main() {
  final realPick = PhotoPicker.pick;
  final realPrepare = PhotoPicker.prepare;
  final picked = Uint8List.fromList([1, 2, 3]);
  final prepared = Uint8List.fromList([4, 5]);

  setUp(() {
    PhotoPicker.pick = () async => picked;
    PhotoPicker.prepare = (bytes) async {
      expect(bytes, picked);
      return prepared;
    };
  });
  tearDown(() {
    PhotoPicker.pick = realPick;
    PhotoPicker.prepare = realPrepare;
  });

  /// Izgaradaki fotoğrafların kimlikleri, sırasıyla.
  List<int> photos(WidgetTester tester) => [
    for (final url in tester.widget<PhotoGrid>(find.byType(PhotoGrid)).photoUrls)
      int.parse(RegExp(r'^http://test/api/photos/(\d+)/thumbnail$').firstMatch(url)!.group(1)!),
  ];

  Finder photo(int index) =>
      find.descendant(of: find.byType(PhotoGrid), matching: find.byType(AppPhoto)).at(index);

  Future<void> openPhoto(WidgetTester tester, int index) async {
    await tester.tap(photo(index));
    await tester.pumpAndSettle();
  }

  Future<void> openDelete(WidgetTester tester, int index) async {
    await openPhoto(tester, index);
    await tester.tapText('Fotoğrafı sil');
    expect(find.text('Fotoğraf silinsin mi?'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(SheetFrame), matching: find.byType(BodyText)),
      findsNothing,
    );
  }

  List<String> requests(TestApp app) => [for (final request in app.fakeApi.requests) '$request'];

  Future<List<int>> sentBytes(FakeRequest request) async {
    final file = (request.body! as FormData).files.single;
    expect((file.key, '${file.value.contentType}'), ('file', 'image/jpeg'));
    // İstek gönderilirken okunan dosya ikinci kez okunamaz.
    return file.value.clone().finalize().expand((bytes) => bytes).toList();
  }

  group('yükleme', () {
    testWidgets('seçim iptal edilince istek gitmez', (tester) async {
      PhotoPicker.pick = () async => null;
      final app = await openPitch(tester);
      await tester.tapText('Ekle');
      expect(app.fakeApi.requests, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('seçici açıkken "Ekle" ikinci kez açmaz', (tester) async {
      var count = 0;
      final picking = Completer<Uint8List?>();
      PhotoPicker.pick = () {
        count++;
        return picking.future;
      };
      await openPitch(tester);
      await tester.tapText('Ekle');
      await tester.tapText('Ekle');
      expect(count, 1);
      picking.complete(null);
      await tester.pumpAndSettle();
      await tester.tapText('Ekle');
      expect(count, 2);
    });

    testWidgets('FR-15: sürerken yükleniyor kutusu durur, fotoğraflara dokunulmaz', (tester) async {
      final app = await openPitch(tester);
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      expect(find.text('Ekle'), findsNothing);
      expect(
        find.descendant(of: find.byType(PhotoGrid), matching: find.byType(SmallSpinner)),
        findsOneWidget,
      );
      await tester.tap(photo(0));
      await tester.pumpBusy();
      expect(find.text('Fotoğrafı sil'), findsNothing);

      held.reply(200, [31, 28, 40]);
      await tester.pumpAndSettle();
      expect(requests(app), ['POST $pitchPath/photos']);
      expect(await tester.runAsync(() => sentBytes(app.fakeApi.requests.single)), prepared);
      expect(photos(tester), [31, 28, 40]);
      expect(find.text('3/5'), findsOneWidget);
      expect(find.text('Ekle'), findsOneWidget);
    });

    testWidgets('düşerse "Yeniden dene" aynı fotoğrafı yeni FormData ile gönderir', (tester) async {
      final app = await openPitch(tester);
      app.fakeApi.offline();
      await tester.tapText('Ekle');
      expect(stripText('Fotoğraf yüklenemedi.'), findsOneWidget);
      expect(find.text('Ekle'), findsOneWidget);

      app.fakeApi.reply(200, [31, 28, 40]);
      await tester.tapText('Yeniden dene');
      final [first, second] = app.fakeApi.requests;
      expect(identical(first.body, second.body), isFalse);
      expect(await tester.runAsync(() => sentBytes(second)), prepared);
      expect(photos(tester), [31, 28, 40]);
    });

    testWidgets('beşinci fotoğraf başka cihazdan eklendiyse ızgara yenilenir', (tester) async {
      final app = await openPitch(
        tester,
        pitch: {
          'photoIds': [1, 2, 3, 4],
        },
      );
      app.fakeApi
        ..error('PHOTO_LIMIT_REACHED')
        ..reply(
          200,
          pitchDetailJson({
            'photoIds': [1, 2, 3, 4, 5],
          }),
        );
      await tester.tapText('Ekle');
      expect(stripText('Bir sahaya en çok 5 fotoğraf eklenir.'), findsOneWidget);
      expect(find.text('Yeniden dene'), findsNothing);
      expect(photos(tester), [1, 2, 3, 4, 5]);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('Ekle'), findsNothing);
    });

    testWidgets('seçici, telefon veya backend açamazsa başka fotoğraf istenir', (tester) async {
      final app = await openPitch(tester);
      Future<void> expectUnreadable(int requestCount) async {
        await tester.tapText('Ekle');
        expect(stripText(_unreadable), findsOneWidget);
        expect(find.text('Yeniden dene'), findsNothing);
        expect(app.fakeApi.requests, hasLength(requestCount));
        ScaffoldMessenger.of(tester.element(find.byType(PhotoGrid))).removeCurrentSnackBar();
        await tester.pumpAndSettle();
      }

      app.fakeApi.error('INVALID_PHOTO');
      await expectUnreadable(1);
      PhotoPicker.prepare = (_) async => throw const UnreadablePhoto();
      await expectUnreadable(1);
      PhotoPicker.pick = () async => throw const UnreadablePhoto();
      await expectUnreadable(1);
      expect(find.text('Ekle'), findsOneWidget);
    });

    testWidgets('hazırlanırken yükleniyor kutusu durur, açılamazsa "Ekle" döner', (tester) async {
      final preparing = Completer<Uint8List>();
      PhotoPicker.prepare = (_) => preparing.future;
      await openPitch(tester);
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      expect(find.text('Ekle'), findsNothing);
      preparing.completeError(const UnreadablePhoto());
      await tester.pumpAndSettle();
      expect(stripText(_unreadable), findsOneWidget);
      expect(find.text('Ekle'), findsOneWidget);
    });

    testWidgets('formdaki kaydedilmemiş ad kalır', (tester) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      app.fakeApi.reply(200, [31, 28, 40]);
      await tester.tapText('Ekle');
      expect(photos(tester), hasLength(3));
      expect(tester.textOf('Saha adı'), 'B Sahası');
    });

    testWidgets('sürerken kaydedilirse iki sonuç da kalır', (tester) async {
      final app = await openPitch(tester);
      await tester.enter('Saha adı', 'B Sahası');
      final upload = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      final save = app.fakeApi.hold();
      await tester.submit('Kaydet', settle: false);
      upload.reply(200, [31, 28, 40]);
      await tester.pumpBusy();
      save.reply(200, pitchDetailJson({'name': 'B Sahası'}));
      await tester.pumpAndSettle();
      expect(photos(tester), [31, 28, 40]);
      expect(stripText('Değişiklikler kaydedildi.'), findsOneWidget);
    });

    testWidgets('sürerken ekrana dönülürse yenileme yükleme bitince yapılır', (tester) async {
      final app = await openPitch(tester);
      final upload = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      await tester.tap(find.text('Yorumlar'));
      await tester.pumpBusy();
      await tester.pumpBusy();
      await tester.binding.handlePopRoute();
      await tester.pumpBusy();
      await tester.pumpBusy();
      expect(requests(app), ['POST $pitchPath/photos']);

      app.fakeApi.reply(
        200,
        pitchDetailJson({
          'photoIds': [31, 28, 40],
          'name': 'Yeni Ad',
        }),
      );
      upload.reply(200, [31, 28, 40]);
      await tester.pumpAndSettle();
      expect(requests(app), ['POST $pitchPath/photos', 'GET $pitchPath']);
      expect(find.text('Yeni Ad'), findsWidgets);
    });

    testWidgets('süren yenilemenin eski cevabı yazılmaz, yenileme yeniden istenir', (tester) async {
      final app = await openPitch(tester);
      await tester.tapText('Yorumlar');
      final refresh = app.fakeApi.hold();
      await app.back(tester);
      final upload = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      refresh.reply(200, pitchDetailJson({'photoIds': <int>[]}));
      await tester.pumpBusy();
      expect(photos(tester), [31, 28]);

      app.fakeApi.reply(
        200,
        pitchDetailJson({
          'photoIds': [31, 28, 40],
          'name': 'Yeni Ad',
        }),
      );
      upload.reply(200, [31, 28, 40]);
      await tester.pumpAndSettle();
      expect(requests(app), ['GET $pitchPath', 'POST $pitchPath/photos', 'GET $pitchPath']);
      expect(find.text('Yeni Ad'), findsWidgets);
    });

    testWidgets('sürerken sekme değişirse hata yine görünür', (tester) async {
      final app = await openPitch(tester);
      final upload = app.fakeApi.hold();
      await tester.tap(find.text('Ekle'));
      await tester.pumpBusy();
      await tester.tap(tester.tab('Çalışma saatleri'));
      await tester.pumpBusy();
      upload.offline();
      await tester.pumpAndSettle();
      expect(stripText('Fotoğraf yüklenemedi.'), findsOneWidget);
    });
  });

  group('kapak', () {
    testWidgets('fotoğraf penceresi; ilk fotoğrafta "Kapak fotoğrafı yap" yoktur', (tester) async {
      await openPitch(tester);
      await openPhoto(tester, 0);
      expect(find.text('Fotoğraf'), findsOneWidget);
      expect(
        tester.widgetList<AppPhoto>(find.byType(AppPhoto)).last.url,
        'http://test/api/photos/31',
      );
      expect(find.text('Kapak fotoğrafı yap'), findsNothing);
      expect(find.byIcon(LucideIcons.trash2), findsOneWidget);
    });

    testWidgets('hemen başa geçer', (tester) async {
      final app = await openPitch(
        tester,
        pitch: {
          'photoIds': [1, 2, 3],
        },
      );
      await openPhoto(tester, 2);
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Kapak fotoğrafı yap'));
      await tester.pumpBusy();
      expect(find.text('Fotoğrafı sil'), findsNothing);
      expect(photos(tester), [3, 1, 2]);
      expect(requests(app), ['POST $pitchPath/photos/3/cover']);

      held.reply(200, [3, 1, 2]);
      await tester.pumpAndSettle();
      expect(photos(tester), [3, 1, 2]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('hata gelirse sıra geri döner', (tester) async {
      final app = await openPitch(
        tester,
        pitch: {
          'photoIds': [1, 2, 3],
        },
      );
      await openPhoto(tester, 1);
      app.fakeApi.offline();
      await tester.tapText('Kapak fotoğrafı yap');
      expect(photos(tester), [1, 2, 3]);
      expect(stripText('Bağlantı kurulamadı.'), findsOneWidget);

      app.fakeApi.reply(200, [2, 1, 3]);
      await tester.tapText('Yeniden dene');
      expect(photos(tester), [2, 1, 3]);
    });
  });

  group('silme', () {
    testWidgets('onay ister; kapak silinince sıradaki kapak olur', (tester) async {
      final app = await openPitch(tester);
      await openDelete(tester, 0);
      await tester.tapText('Vazgeç');
      expect(app.fakeApi.requests, isEmpty);

      await openDelete(tester, 0);
      app.fakeApi.reply(200, [28]);
      await tester.submit('Sil');
      expect(requests(app), ['DELETE $pitchPath/photos/31']);
      expect(find.text('Fotoğraf silinsin mi?'), findsNothing);
      expect(photos(tester), [28]);
      expect(find.text('Kapak'), findsOneWidget);
    });

    testWidgets('bağlantı hatası pencerede yazar', (tester) async {
      final app = await openPitch(tester);
      await openDelete(tester, 1);
      app.fakeApi.offline();
      await tester.submit('Sil');
      expect(find.text('Bağlantı kurulamadı. Yeniden dene.'), findsOneWidget);
      expect(photos(tester), [31, 28]);
    });

    testWidgets('fotoğraf zaten silinmişse pencere kapanır, liste yenilenir', (tester) async {
      final app = await openPitch(tester);
      await openDelete(tester, 1);
      app.fakeApi
        ..error('NOT_FOUND', status: 404)
        ..reply(
          200,
          pitchDetailJson({
            'photoIds': [31],
          }),
        );
      await tester.submit('Sil');
      expect(find.text('Fotoğraf silinsin mi?'), findsNothing);
      expect(photos(tester), [31]);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('FR-70: çalışanda sahip askıya alınırsa', () {
    void expectSuspended() {
      expect(find.byType(OwnerSuspendedView), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Fotoğraf silinsin mi?'), findsNothing);
    }

    testWidgets('kapak yaparken askı görünümü açılır', (tester) async {
      final app = await openPitch(tester, visitor: Visitor.employee);
      await openPhoto(tester, 1);
      app.fakeApi.error('OWNER_SUSPENDED', status: 403);
      await tester.tapText('Kapak fotoğrafı yap');
      expectSuspended();
    });

    testWidgets('silerken askı görünümü açılır', (tester) async {
      final app = await openPitch(tester, visitor: Visitor.employee);
      await openDelete(tester, 1);
      app.fakeApi.error('OWNER_SUSPENDED', status: 403);
      await tester.submit('Sil');
      expectSuspended();
    });

    testWidgets('yüklerken askı görünümü açılır', (tester) async {
      final app = await openPitch(tester, visitor: Visitor.employee);
      app.fakeApi.error('OWNER_SUSPENDED', status: 403);
      await tester.tapText('Ekle');
      expectSuspended();
    });
  });
}
