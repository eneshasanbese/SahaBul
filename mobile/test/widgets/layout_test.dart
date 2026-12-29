import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/widgets/bars/bottom_bar.dart';
import 'package:sahabul/widgets/bars/selection_bar.dart';
import 'package:sahabul/widgets/buttons/icon_link.dart';
import 'package:sahabul/widgets/buttons/primary_button.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/layout/content_width.dart';
import 'package:sahabul/widgets/layout/form_body.dart';
import 'package:sahabul/widgets/states/paged_list.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';
import 'package:sahabul/widgets/states/state_builder.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/inner_header.dart';
import 'package:sahabul/widgets/text/main_header.dart';
import 'package:sahabul/widgets/text/step_line.dart';

import '../support/numbers_provider.dart';
import '../support/screen.dart';
import '../support/test_app.dart';

void main() {
  group('FR-65: AppFrame', () {
    testWidgets('telefonun yazı boyutu 2 kat iken uygulamadaki yazı 1,3 kat büyür', (tester) async {
      setScreen(tester, const Size(360, 720), textScale: 2);
      await TestApp().pump(tester);

      final context = tester.element(find.text('Giriş'));
      expect(MediaQuery.textScalerOf(context).scale(10), 13);
    });

    for (final (shortestSide, orientations) in [
      (360.0, ['DeviceOrientation.portraitUp']),
      (800.0, [for (final orientation in DeviceOrientation.values) '$orientation']),
    ]) {
      testWidgets('kısa kenarı $shortestSide olan cihazın yönleri', (tester) async {
        final requested = <Object?>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            requested.add(call.arguments);
          }
          return null;
        });
        tester.view.display
          ..devicePixelRatio = 2
          ..size = Size(1280 * 2, shortestSide * 2);
        addTearDown(tester.view.display.reset);

        await TestApp().pump(tester);

        expect(requested, [orientations]);
      });
    }
  });

  testWidgets('FR-65: ContentWidth içeriği ortada en çok 600 genişlikte tutar', (tester) async {
    const child = SizedBox(key: ValueKey('içerik'), height: 40);
    setScreen(tester, const Size(1000, 700));
    await pumpComponent(tester, const ContentWidth(child: child));
    expect(tester.getRect(find.byKey(child.key!)), const Rect.fromLTWH(200, 0, 600, 40));

    setScreen(tester, const Size(320, 700));
    await tester.pump();
    expect(tester.getRect(find.byKey(child.key!)), const Rect.fromLTWH(0, 0, 320, 40));
  });

  group('FR-65: 1000 genişlikte yazılar ve düğmeler ortadaki 600 içindedir', () {
    final today = DateTime.utc(2026, 12, 24);
    final loaded = NumbersProvider(3);
    final failed = NumbersProvider(3)..offline = true;
    final empty = NumbersProvider(0);

    Widget states(NumbersProvider provider) => StateBuilder(
      provider,
      const SkeletonBox(double.infinity, 74, 14),
      const StatusView(LucideIcons.bell, 'Henüz bildirim yok', 'Yeni bildirimler burada çıkar.'),
      (_, data) => Text('${data.totalItems} kayıt'),
    );

    for (final (name, component) in <(String, Widget)>[
      (
        'MainHeader',
        const MainHeader('Sahalar', action: IconLink(LucideIcons.plus, 'Ekle', _nothing)),
      ),
      ('InnerHeader', const InnerHeader('Kayıt', step: '1/2', trailing: Icon(LucideIcons.flag))),
      ('StepLine', const StepLine(2, 1)),
      ('AppTabs', AppTabs(const ['Yaklaşan', 'Geçmiş'], 0, (_) {})),
      ('DayPicker', DayPicker([today], today, today, (_) {})),
      ('FormBody', const FormBody([Text('Ad')], bottom: PrimaryButton('Kaydet', _nothing))),
      (
        'PagedList',
        PagedList(loaded, (item, _) => Text('${item.id}'), header: const Text('3 kayıt')),
      ),
      (
        'SelectionBar',
        const SelectionBar(Text('21:00'), '1.500 TL', PrimaryButton('Öde', _nothing)),
      ),
      ('BottomBar', const BottomBar(PrimaryButton('Davet et', _nothing))),
      ('StateBuilder, yükleniyor', states(NumbersProvider(3))),
      ('StateBuilder, hata', states(failed)),
      ('StateBuilder, boş', states(empty)),
    ]) {
      testWidgets(name, (tester) async {
        setScreen(tester, const Size(1000, 700));
        await Future.wait([loaded.load(), failed.load(), empty.load()]);
        await pumpComponent(tester, SizedBox(width: double.infinity, child: component));

        final contents = find.byWidgetPredicate(
          (widget) =>
              widget is RichText ||
              widget is InkWell ||
              widget is SkeletonBox ||
              widget is Container && widget.constraints?.maxHeight == 4,
        );
        expect(contents, findsWidgets);
        for (final element in contents.evaluate()) {
          final rect = tester.getRect(find.byElementPredicate((other) => other == element));
          expect(rect.left, greaterThanOrEqualTo(200), reason: '${element.widget}');
          expect(rect.right, lessThanOrEqualTo(800), reason: '${element.widget}');
        }
        if (component is MainHeader || component is InnerHeader) {
          expect(tester.getSize(find.byWidget(component)).width, 1000);
        }
      });
    }
  });

  group('FR-65: FieldPair', () {
    Future<(Rect, Rect)> pair(
      WidgetTester tester,
      double width, {
      double textScale = 1,
      double gap = 13,
    }) async {
      setScreen(tester, Size(width, 640), textScale: textScale);
      final [first, second] = [
        for (final label in ['Gündüz', 'Akşam'])
          AppField(label, TextEditingController(), key: ValueKey(label)),
      ];
      await pumpScreen(tester, Scaffold(body: FormBody([FieldPair(first, second)], gap: gap)));
      return (tester.getRect(find.byWidget(first)), tester.getRect(find.byWidget(second)));
    }

    testWidgets('360 genişlikte yan yana ve eşittir', (tester) async {
      final (first, second) = await pair(tester, 360);
      expect(second.top, first.top);
      expect(second.left, first.right + 10);
      expect(second.width, first.width);
    });

    testWidgets('359 genişlikte ve büyük yazıda, sayfanın aralığıyla alt altadır', (tester) async {
      for (final (width, textScale, gap) in [(359.0, 1.0, 13.0), (360.0, 1.15, 10.0)]) {
        final (first, second) = await pair(tester, width, textScale: textScale, gap: gap);
        expect(second.top, first.bottom + gap);
        expect(second.width, first.width);
        expect(first.width, width - 36);
      }
    });
  });

  group('FR-65: FormBody', () {
    const button = ValueKey('düğme');

    Widget form({int fields = 2, Widget? header, bool hasBottom = true}) => Scaffold(
      body: FormBody(
        [for (var i = 0; i < fields; i++) SizedBox(key: ValueKey(i), height: 60)],
        header: header,
        bottom: hasBottom ? const SizedBox(height: 48) : null,
        bottomKey: button,
      ),
    );

    testWidgets('kısa formda düğme ekranın altından 18 yukarıdadır', (tester) async {
      setScreen(tester, const Size(360, 640));
      await pumpScreen(tester, form());

      expect(tester.getRect(find.byKey(const ValueKey(0))), const Rect.fromLTWH(18, 16, 324, 60));
      expect(tester.getRect(find.byKey(const ValueKey(1))).top, 16 + 60 + 13);
      expect(tester.getRect(find.byKey(button)), const Rect.fromLTWH(18, 574, 324, 48));
    });

    testWidgets('hareket çubuğu varsa düğme onun da üstündedir', (tester) async {
      setScreen(tester, const Size(360, 640));
      setSystemBars(tester, bottom: 24);
      await pumpScreen(tester, form());

      expect(tester.getRect(find.byKey(button)).bottom, 640 - 24 - 18);
    });

    testWidgets('kısa ekranda düğme içeriğin sonundadır, kaydırınca görünür', (tester) async {
      setScreen(tester, const Size(360, 300));
      await pumpScreen(tester, form(fields: 5));
      expect(find.byKey(button).hitTestable(), findsNothing);

      // Sağ ve sol kenardaki boşluktan da kaydırılır.
      await tester.dragFrom(const Offset(4, 200), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(button)).bottom, 300 - 18);
      final last = tester.getRect(find.byKey(const ValueKey(4)));
      expect(tester.getRect(find.byKey(button)).top, last.bottom + 13);
    });

    testWidgets('header kenar boşluksuz, tam genişlikte çizilir ve kayar', (tester) async {
      const header = SizedBox(key: ValueKey('başlık'), height: 170, width: double.infinity);
      setScreen(tester, const Size(1000, 400));
      await pumpScreen(tester, form(fields: 6, header: header));
      expect(tester.getRect(find.byKey(header.key!)), const Rect.fromLTWH(0, 0, 1000, 170));

      await tester.drag(find.byType(FormBody), const Offset(0, -100));
      await tester.pump();
      expect(tester.getRect(find.byKey(header.key!)).top, lessThan(0));
    });

    testWidgets('düğmesiz sayfanın sonunda 18 boşluk kalır', (tester) async {
      setScreen(tester, const Size(360, 300));
      await pumpScreen(tester, form(fields: 6, hasBottom: false));
      await tester.drag(find.byType(FormBody), const Offset(0, -900));
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(const ValueKey(5))).bottom, 300 - 18);
    });
  });
}

void _nothing() {}
