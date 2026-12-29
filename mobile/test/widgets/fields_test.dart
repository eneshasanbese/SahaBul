import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/day_range.dart';
import 'package:sahabul/core/form_errors.dart';
import 'package:sahabul/core/formats.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/app_badge.dart';
import 'package:sahabul/widgets/fields/app_field.dart';
import 'package:sahabul/widgets/fields/app_text_area.dart';
import 'package:sahabul/widgets/fields/check_row.dart';
import 'package:sahabul/widgets/fields/code_field.dart';
import 'package:sahabul/widgets/fields/day_picker.dart';
import 'package:sahabul/widgets/fields/field_box.dart';
import 'package:sahabul/widgets/fields/field_pair.dart';
import 'package:sahabul/widgets/fields/filter_chips.dart';
import 'package:sahabul/widgets/fields/filter_row.dart';
import 'package:sahabul/widgets/fields/month_calendar.dart';
import 'package:sahabul/widgets/fields/password_field.dart';
import 'package:sahabul/widgets/fields/phone_field.dart';
import 'package:sahabul/widgets/fields/row_form.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/fields/segmented_picker.dart';
import 'package:sahabul/widgets/fields/select_field.dart';

import '../support/screen.dart';

const _colors = AppColors.light;

void main() {
  Color borderOf(WidgetTester tester, Finder field) {
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.descendant(of: field, matching: find.byType(FieldBox)),
            matching: find.byType(Container),
          )
          .first,
    );
    return ((box.decoration! as BoxDecoration).border! as Border).top.color;
  }

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  group('alan', () {
    testWidgets('kutusu 48 yüksekliktedir; boşken ipucu ve yardım yazısı görünür', (tester) async {
      await pumpComponent(
        tester,
        AppField('Ad', TextEditingController(), hint: 'Adın', helper: 'En çok 50 harf'),
      );
      expect(tester.getSize(find.byType(FieldBox)).height, 48);
      expect(find.text('Adın'), findsOneWidget);
      expect(find.text('En çok 50 harf'), findsOneWidget);
      expect(borderOf(tester, find.byType(AppField)), _colors.fieldBorder);
    });

    testWidgets('hata yardım yazısının yerine geçer, değer değişince kalkar', (tester) async {
      final errors = FormErrors()..set('name', 'Adını yaz.');
      final controller = TextEditingController();
      await pumpComponent(
        tester,
        ListenableBuilder(
          listenable: errors,
          builder: (_, _) => AppField(
            'Ad',
            controller,
            helper: 'En çok 50 harf',
            error: errors.of('name'),
            onChanged: (_) => errors.clear('name'),
          ),
        ),
      );
      expect(find.text('Adını yaz.'), findsOneWidget);
      expect(find.text('En çok 50 harf'), findsNothing);
      expect(borderOf(tester, find.byType(AppField)), _colors.danger);

      controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      expect(find.text('Adını yaz.'), findsOneWidget, reason: 'imleç hareketi hatayı silmez');

      await tester.enterText(find.byType(TextField), 'Can');
      await tester.pump();
      expect(find.text('Adını yaz.'), findsNothing);
      expect(find.text('En çok 50 harf'), findsOneWidget);
    });

    testWidgets('boş hatada yalnız kenar hata renginde olur', (tester) async {
      await pumpComponent(
        tester,
        AppField('Ad', TextEditingController(), helper: 'Yardım', error: ''),
      );
      expect(borderOf(tester, find.byType(AppField)), _colors.danger);
      expect(find.text('Yardım'), findsOneWidget);
    });

    testWidgets('pasif alana yazılmaz', (tester) async {
      await pumpComponent(tester, AppField('Ad', TextEditingController(), enabled: false));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(borderOf(tester, find.byType(AppField)), _colors.border);
    });

    testWidgets('secret alanı telefon doldurmaz, kaydetmez ve klavye öğrenmez', (tester) async {
      await pumpComponent(tester, AppField('Kart', TextEditingController(), secret: true));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofillHints, isNull);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
    });
  });

  testWidgets('parola gizli gelir, simgeyle görünür ve yeniden gizlenir', (tester) async {
    await pumpComponent(tester, PasswordField('Parola', TextEditingController(text: 'gizli')));
    bool hidden() => tester.widget<TextField>(find.byType(TextField)).obscureText;
    expect(hidden(), isTrue);

    await tester.tap(find.byIcon(LucideIcons.eye));
    await tester.pump();
    expect(hidden(), isFalse);

    await tester.tap(find.byIcon(LucideIcons.eyeOff));
    await tester.pump();
    expect(hidden(), isTrue);
  });

  testWidgets('metin alanının sayacı ve sınırı', (tester) async {
    final controller = TextEditingController();
    await pumpComponent(tester, AppTextArea('Yorum', controller, 500, helper: 'İsteğe bağlı'));
    expect(tester.getSize(find.byType(FieldBox)).height, 104);
    expect(find.text('0/500'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '😀' * 300);
    await tester.pump();
    expect(controller.text, '😀' * 250);
    expect(find.text('500/500'), findsOneWidget);
  });

  group('telefon alanı', () {
    testWidgets('yapıştırılan üç yazım aynı değeri verir', (tester) async {
      for (final pasted in ['05001112233', '+90 500 111 22 33', '905001112233', '5001112233']) {
        final controller = TextEditingController();
        await pumpComponent(tester, PhoneField(controller));
        await tester.enterText(find.byType(TextField), pasted);
        expect(controller.text, '500 111 22 33', reason: pasted);
        expect(controller.phone, '+905001112233', reason: pasted);
      }
    });

    testWidgets('boş alanın değeri boştur; kayıtlı numara gruplanarak yazılır', (tester) async {
      final controller = TextEditingController();
      expect(controller.phone, '');
      controller.phone = '+905001112233';
      expect(controller.text, '500 111 22 33');
    });

    testWidgets('"+90" yazısı kaldırılabilir', (tester) async {
      await pumpComponent(tester, PhoneField(TextEditingController()));
      expect(find.text('+90'), findsOneWidget);
      expect(find.text('5XX XXX XX XX'), findsOneWidget);
      await pumpComponent(tester, PhoneField(TextEditingController(), prefix: false));
      expect(find.text('+90'), findsNothing);
    });

    test('araya yazarken imleç yerinde kalır, dolu alanda son rakam kaybolmaz', () {
      final formatter = PhoneFormatter();
      TextEditingValue at(String text, int caret) => TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: caret),
      );

      expect(formatter.formatEditUpdate(at('500 111', 1), at('5900 111', 2)), at('590 011 1', 2));
      expect(formatter.formatEditUpdate(at('500', 3), at('5001', 4)), at('500 1', 5));
      final full = at('500 111 22 33', 1);
      expect(formatter.formatEditUpdate(full, at('5900 111 22 33', 2)), full);
      expect(
        formatter.formatEditUpdate(at('', 0), at('+90 500 111 22 33', 7)),
        at('500 111 22 33', 3),
      );
    });
  });

  group('kod alanı', () {
    testWidgets('yapıştırılan yazının ilk altı rakamı kalır', (tester) async {
      final controller = TextEditingController();
      final changes = <String>[];
      await pumpComponent(tester, CodeField(controller, onChanged: changes.add));

      await tester.enterText(find.byType(TextField), '12a 34567');
      await tester.pump();

      expect(controller.text, '123456');
      expect(changes, ['123456']);
      for (final digit in ['1', '2', '3', '4', '5', '6']) {
        expect(find.text(digit), findsOneWidget);
      }
    });

    testWidgets('dolu kutuya dokununca da yazılan rakam sona eklenir', (tester) async {
      final controller = TextEditingController(text: '123');
      await pumpComponent(tester, CodeField(controller));
      await tester.tapAt(tester.getCenter(find.text('1')));
      await tester.pumpAndSettle();
      expect(controller.selection, const TextSelection.collapsed(offset: 3));
    });

    testWidgets('sıradaki kutu bağlantı renginde, hatada bütün kutular hata rengindedir', (
      tester,
    ) async {
      List<(Color, double)> borders() => [
        for (final box in tester.widgetList<Container>(
          find.descendant(of: find.byType(CodeField), matching: find.byType(Container)),
        ))
          if (box.decoration case BoxDecoration(border: Border(:final top))) (top.color, top.width),
      ];

      await pumpComponent(tester, CodeField(TextEditingController(text: '12')));
      expect(borders(), [
        for (var i = 0; i < 6; i++) i == 2 ? (_colors.link, 2.0) : (_colors.fieldBorder, 1.5),
      ]);

      await pumpComponent(
        tester,
        CodeField(TextEditingController(text: '12'), error: 'Kod yanlış.'),
      );
      expect(borders(), List.filled(6, (_colors.danger, 1.5)));
      expect(find.text('Kod yanlış.'), findsOneWidget);
    });
  });

  testWidgets('alan çiftinin yardım ve hata yazısı ortaktır', (tester) async {
    FieldPair pair({String? error}) => FieldPair(
      SelectField('İl', null, () {}, error: error == null ? null : ''),
      const SelectField('İlçe', null, null),
      helper: 'Sahanın yeri',
      error: error,
    );
    await pumpComponent(tester, pair());
    expect(find.text('Sahanın yeri'), findsOneWidget);

    await pumpComponent(tester, pair(error: 'İli seç.'));
    expect(find.text('Sahanın yeri'), findsNothing);
    expect(find.text('İli seç.'), findsOneWidget);
    expect(borderOf(tester, find.byType(SelectField).first), _colors.danger);
  });

  testWidgets('seçim alanı seçilmemişken "Seç" yazar; pasifken dokunulmaz', (tester) async {
    var taps = 0;
    await pumpComponent(tester, SelectField('İl', null, () => taps++));
    expect(colorOf(tester, 'Seç'), _colors.hint);
    await tester.tap(find.byIcon(LucideIcons.chevronDown));
    expect(taps, 1);

    await pumpComponent(tester, SelectField('İl', 'Bursa', () => taps++));
    expect(find.text('Seç'), findsNothing);
    expect(colorOf(tester, 'Bursa'), _colors.text);

    await pumpComponent(tester, const SelectField('İl', 'Bursa', null));
    expect(colorOf(tester, 'Bursa'), _colors.hint);
    expect(borderOf(tester, find.byType(SelectField)), _colors.border);
  });

  testWidgets('parçalı seçicide seçili parça renklidir, dokunulanın sırası bildirilir', (
    tester,
  ) async {
    final selected = <int>[];
    await pumpComponent(tester, SegmentedPicker(const ['Oyuncu', 'İşletme'], 0, selected.add));
    expect(colorOf(tester, 'Oyuncu'), _colors.onSegment);
    expect(colorOf(tester, 'İşletme'), _colors.textMuted);
    await tester.tap(find.text('İşletme'));
    expect(selected, [1]);
  });

  testWidgets('filtre düğmesi ve rozeti', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SearchField(TextEditingController(), 'Saha ara', onFilter: () => taps++, filterCount: 2),
    );
    expect(find.text('Saha ara'), findsOneWidget);
    expect(find.widgetWithText(AppBadge, '2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Filtrele')));
    expect(taps, 1);

    await pumpComponent(tester, SearchField(TextEditingController(), 'İşletme ara'));
    expect(find.byIcon(LucideIcons.slidersHorizontal), findsNothing);

    await pumpComponent(tester, FilterRow('12 ilan', () => taps++, 0));
    expect(find.text('12 ilan'), findsOneWidget);
    expect(find.byType(AppBadge), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.slidersHorizontal));
    expect(taps, 2);
  });

  testWidgets('filtre etiketine dokununca o filtre kalkar', (tester) async {
    final removed = <String>[];
    await pumpComponent(
      tester,
      FilterChips([
        for (final name in ['Kadıköy', 'En az 4 puan']) FilterItem(name, () => removed.add(name)),
      ]),
    );
    await tester.tap(find.text('En az 4 puan'));
    expect(removed, ['En az 4 puan']);
  });

  testWidgets('onay kutusunun yazısına dokununca da işaretlenir', (tester) async {
    final changes = <bool>[];
    await pumpComponent(tester, CheckRow('Kuralları okudum', false, changes.add));
    expect(find.byIcon(LucideIcons.check), findsNothing);
    await tester.tap(find.text('Kuralları okudum'));
    expect(changes, [true]);

    await pumpComponent(tester, CheckRow('Kuralları okudum', true, changes.add, error: 'Onayla.'));
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(find.text('Onayla.'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.check));
    expect(changes, [true, false]);
  });

  testWidgets('satır formunun silme düğmesi tek satırda yoktur ve başlığı yükseltmez', (
    tester,
  ) async {
    const field = SelectField('Mevki', null, null);
    await pumpComponent(tester, const RowForm('1. satır', [field]));
    expect(find.byIcon(LucideIcons.x), findsNothing);
    final height = tester.getSize(find.byType(RowForm)).height;

    var removed = 0;
    await pumpComponent(tester, RowForm('1. satır', const [field], onRemove: () => removed++));
    expect(tester.getSize(find.byType(RowForm)).height, height);
    await tester.tap(find.byIcon(LucideIcons.x));
    expect(removed, 1);
  });

  group('ay takvimi', () {
    final today = DateTime.utc(2026, 12, 24);
    DateTime day(int day) => DateTime.utc(2026, 12, day);

    Future<List<DayRange>> pumpCalendar(
      WidgetTester tester,
      DayRange selection, {
      bool range = false,
    }) async {
      final selected = <DayRange>[];
      await pumpComponent(
        tester,
        MonthCalendar(
          key: UniqueKey(),
          today,
          selection,
          (day) => !day.isAfter(today) && day.year == 2026,
          selected.add,
          range: range,
        ),
      );
      return selected;
    }

    testWidgets('seçimin son gününün ayıyla açılır; seçilebilir günü olmayan aya geçilmez', (
      tester,
    ) async {
      await pumpCalendar(tester, DayRange(DateTime.utc(2026, 11, 28), day(5)));
      expect(find.text('Aralık 2026'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.chevronRight), warnIfMissed: false);
      await tester.pump();
      expect(find.text('Aralık 2026'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pump();
      expect(find.text('Kasım 2026'), findsOneWidget);
      expect(find.text('31'), findsNothing);
    });

    testWidgets('günler doğru sütundadır', (tester) async {
      await pumpCalendar(tester, DayRange(day(5)));
      for (final (number, weekday) in [(1, 'Sal'), (6, 'Paz'), (7, 'Pzt'), (31, 'Per')]) {
        expect(
          tester.getCenter(find.text('$number')).dx,
          moreOrLessEquals(tester.getCenter(find.text(weekday)).dx, epsilon: 1),
          reason: '$number ${Formats.weekday(day(number))}',
        );
      }
    });

    testWidgets('seçilemeyen gün dokunuşa cevap vermez', (tester) async {
      final selected = await pumpCalendar(tester, DayRange(day(5)));
      expect(colorOf(tester, '25'), _colors.hint);
      await tester.tap(find.text('25'), warnIfMissed: false);
      expect(selected, isEmpty);
      await tester.tap(find.text('24'));
      expect(selected, [DayRange(day(24))]);
    });

    testWidgets('aralıkta ikinci dokunuş bitişi seçer, üçüncüsü yeniden başlatır', (tester) async {
      var selected = await pumpCalendar(tester, DayRange(day(5)), range: true);
      await tester.tap(find.text('9'));
      expect(selected, [DayRange(day(5), day(9))]);

      selected = await pumpCalendar(tester, DayRange(day(5), day(9)), range: true);
      await tester.tap(find.text('7'));
      expect(selected, [DayRange(day(7))]);

      selected = await pumpCalendar(tester, DayRange(day(5)), range: true);
      await tester.tap(find.text('3'));
      expect(selected, [DayRange(day(3))]);
    });

    testWidgets('aralığın uçları seçili gün, arası bilgi kutusu rengindedir', (tester) async {
      await pumpCalendar(tester, DayRange(day(5), day(8)), range: true);
      Color? background(int number) {
        final box = tester.widget<Ink>(
          find.ancestor(of: find.text('$number'), matching: find.byType(Ink)),
        );
        return (box.decoration! as BoxDecoration).color;
      }

      expect(
        [for (var number = 4; number <= 9; number++) background(number)],
        [null, _colors.primary, _colors.infoBox, _colors.infoBox, _colors.primary, null],
      );
      expect(colorOf(tester, '5'), _colors.onPrimary);
      expect(colorOf(tester, '24'), _colors.link);
    });
  });

  group('gün seçici', () {
    final today = DateTime.utc(2026, 12, 24);
    final days = [for (var i = -30; i <= 14; i++) today.add(Duration(days: i))];

    testWidgets('seçili gün görünmüyorsa ortada açılır', (tester) async {
      setScreen(tester, const Size(360, 640));
      await pumpComponent(tester, DayPicker(days, today, today, (_) {}));
      expect(tester.getCenter(find.text('Bugün')).dx, moreOrLessEquals(180, epsilon: 1));
    });

    testWidgets('geçmiş, seçili ve sonraki günün renkleri; dokunulan gün bildirilir', (
      tester,
    ) async {
      final selected = <DateTime>[];
      final week = days.where((day) => day.difference(today).inDays.abs() <= 3).toList();
      await pumpComponent(tester, DayPicker(week, today, today, selected.add));
      expect(colorOf(tester, 'Bugün'), _colors.onPrimary);
      expect(colorOf(tester, 'Çar'), _colors.hint);
      expect(colorOf(tester, 'Cum'), _colors.textMuted);
      await tester.tap(find.text('Cum'));
      expect(selected, [DateTime.utc(2026, 12, 25)]);
    });

    testWidgets('görünen gün için kaymaz, sondaki günde sınırda durur', (tester) async {
      setScreen(tester, const Size(360, 640));
      ScrollPosition position() => tester.state<ScrollableState>(find.byType(Scrollable)).position;

      await pumpComponent(tester, DayPicker(key: UniqueKey(), days, today, days[5], (_) {}));
      expect(position().pixels, 0);
      await pumpComponent(tester, DayPicker(key: UniqueKey(), days, today, days.last, (_) {}));
      expect(position().pixels, position().maxScrollExtent);
      expect(position().maxScrollExtent, 18 + 45 * 50 + 44 * 8 + 18 - 360);
    });
  });
}
