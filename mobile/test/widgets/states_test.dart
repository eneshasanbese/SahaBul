import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/load_provider.dart';
import 'package:sahabul/widgets/states/paged_list.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/states/state_builder.dart';
import 'package:sahabul/widgets/states/status_view.dart';

import '../support/numbers_provider.dart';
import '../support/screen.dart';

void main() {
  group('FR-64: StateBuilder', () {
    Future<void> pumpStates(
      WidgetTester tester,
      _Names provider, {
      Widget? Function(AppError)? error,
    }) => pumpScreen(
      tester,
      Scaffold(
        body: StateBuilder(
          provider,
          const SkeletonBox(140, 14, 5),
          const StatusView(LucideIcons.bell, 'Henüz kayıt yok', 'Kayıtlar burada çıkar.'),
          (_, names) => Text(names.join(', ')),
          error: error,
        ),
      ),
    );

    testWidgets('yükleniyor, veri ve boş', (tester) async {
      final provider = _Names();
      await pumpStates(tester, provider);
      expect(find.byType(SkeletonBox), findsOneWidget);

      provider.answer = ['Ali', 'Ece'];
      await provider.load();
      await tester.pump();
      expect(find.text('Ali, Ece'), findsOneWidget);
      expect(find.byType(SkeletonBox), findsNothing);

      provider.answer = [];
      await provider.load();
      await tester.pump();
      expect(find.text('Henüz kayıt yok'), findsOneWidget);
    });

    testWidgets('bağlantı ve sunucu hatası; "Yeniden dene" yeniden yükler', (tester) async {
      for (final (error, icon, title, text) in [
        (
          const ConnectionError(),
          LucideIcons.wifiOff,
          'Bağlantı kurulamadı',
          'İnternetini kontrol edip yeniden dene.',
        ),
        (
          const ServerError(),
          LucideIcons.triangleAlert,
          'Bir sorun oluştu',
          'Sorun bizden kaynaklanıyor. Biraz sonra yeniden dene.',
        ),
        (
          const ApiError(status: 409, code: 'BILINMEYEN'),
          LucideIcons.triangleAlert,
          'Bir sorun oluştu',
          'Sorun bizden kaynaklanıyor. Biraz sonra yeniden dene.',
        ),
      ]) {
        final provider = _Names()..failure = error;
        await provider.load();
        await pumpStates(tester, provider);
        expect(find.byIcon(icon), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(find.text(text), findsOneWidget);

        provider
          ..failure = null
          ..answer = ['Ali'];
        await tester.tap(find.text('Yeniden dene'));
        await tester.pump();
        await tester.pump();
        expect(find.text('Ali'), findsOneWidget);
      }
    });

    testWidgets('kendi görünümü olan hata kodunda o görünüm çıkar', (tester) async {
      Widget? error(AppError error) =>
          error is ApiError && error.code == 'NOT_FOUND' ? const Text('Kayıt yok') : null;

      final provider = _Names()..failure = const ApiError(status: 404, code: 'NOT_FOUND');
      await provider.load();
      await pumpStates(tester, provider, error: error);
      expect(find.text('Kayıt yok'), findsOneWidget);

      provider.failure = const ConnectionError();
      await provider.load();
      await tester.pump();
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
    });

    testWidgets('durum görünümü kalan alanın ortasındadır', (tester) async {
      setScreen(tester, const Size(360, 640));
      await pumpScreen(
        tester,
        const Scaffold(body: StatusView(LucideIcons.bell, 'Başlık', 'Açıklama')),
      );
      final circle = tester.getRect(
        find.ancestor(of: find.byIcon(LucideIcons.bell), matching: find.byType(Container)),
      );
      expect(circle.size, const Size.square(72));
      expect(circle.center.dx, 180);
      final bottom = tester.getRect(find.text('Açıklama')).bottom;
      expect((circle.top + bottom) / 2, moreOrLessEquals(320, epsilon: 1));
    });
  });

  group('FR-64: PagedList', () {
    Future<void> pumpList(WidgetTester tester, NumbersProvider provider) => pumpScreen(
      tester,
      Scaffold(
        body: PagedList(
          provider,
          (item, _) => SizedBox(height: 100, child: Text('kayıt ${item.id}')),
          header: const Text('üst'),
        ),
      ),
    );

    // Yükleniyor işareti hiç durmadığı için `pumpAndSettle` kullanılmaz.
    Future<void> settle(WidgetTester tester) async {
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    // Liste, görünmeyen kartların yüksekliğini tahmin eder; sona iki adımda varılır.
    Future<void> scrollToEnd(WidgetTester tester) async {
      for (var step = 0; step < 2; step++) {
        position(tester).jumpTo(position(tester).maxScrollExtent);
        await tester.pump();
      }
      await settle(tester);
    }

    testWidgets('sona gelince devamı ister, liste bitince sonunda bir şey kalmaz', (tester) async {
      final provider = NumbersProvider(45);
      await provider.load();
      await pumpList(tester, provider);
      await settle(tester);
      expect(find.text('üst'), findsOneWidget);
      expect(provider.requested, [0]);

      for (var page = 0; page < 4; page++) {
        await scrollToEnd(tester);
      }

      expect(provider.requested, [0, 1, 2]);
      expect(find.text('kayıt 44'), findsOneWidget);
      expect(find.byType(SmallSpinner), findsNothing);
    });

    testWidgets('devam beklenirken son kartın 16 altında işaret döner', (tester) async {
      final provider = NumbersProvider(45);
      await provider.load();
      final gate = provider.hold();
      await pumpList(tester, provider);
      await scrollToEnd(tester);

      final card = find.ancestor(of: find.text('kayıt 19'), matching: find.byType(SizedBox)).first;
      expect(tester.getRect(find.byType(SmallSpinner)).top, tester.getRect(card).bottom + 16);
      gate.complete();
      await settle(tester);
    });

    testWidgets('düşen devam kendiliğinden yeniden istenmez', (tester) async {
      final provider = NumbersProvider(45);
      await provider.load();
      provider.offline = true;
      await pumpList(tester, provider);
      await scrollToEnd(tester);
      await scrollToEnd(tester);
      expect(find.textContaining('Devamı yüklenemedi.'), findsOneWidget);
      expect(find.text('kayıt 19'), findsOneWidget);
      expect(provider.requested, [0, 1]);

      provider.offline = false;
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await settle(tester);
      expect(provider.requested, [0, 1, 1]);
      expect(find.text('kayıt 20'), findsOneWidget);
    });

    testWidgets('yenilemede yer kalır, load() ile gelen liste en üstten başlar', (tester) async {
      final provider = NumbersProvider(45);
      await provider.load();
      await pumpList(tester, provider);
      position(tester).jumpTo(700);
      await settle(tester);

      await provider.refresh();
      await settle(tester);
      expect(position(tester).pixels, 700);

      await provider.load();
      await settle(tester);
      expect(position(tester).pixels, 0);
    });

    testWidgets('sekme değişip geri gelince yer kalır', (tester) async {
      final [first, second] = [NumbersProvider(45), NumbersProvider(45)];
      await first.load();
      await second.load();
      await pumpList(tester, first);
      position(tester).jumpTo(700);
      await settle(tester);

      await pumpList(tester, second);
      expect(position(tester).pixels, 0);
      await pumpList(tester, first);
      expect(position(tester).pixels, 700);
    });

    testWidgets('son kart görünürken düşen yenilemeden sonra devam istenir', (tester) async {
      final provider = NumbersProvider(45);
      await provider.load();
      await pumpList(tester, provider);
      final gate = provider.hold();
      provider.offline = true;
      final refresh = provider.refresh();
      provider
        ..release()
        ..offline = false;
      await scrollToEnd(tester);
      expect(provider.requested, [0, 0]);

      gate.complete();
      await refresh;
      await settle(tester);
      expect(provider.requested, [0, 0, 1]);
      expect(find.text('kayıt 20'), findsOneWidget);
    });
  });
}

class _Names extends LoadProvider<List<String>> {
  List<String> answer = [];
  AppError? failure;

  @override
  Future<List<String>> fetch() async => failure == null ? answer : throw failure!;
}
