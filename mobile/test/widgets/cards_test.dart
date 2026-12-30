import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/theme/app_colors.dart';
import 'package:sahabul/widgets/buttons/secondary_button_pair.dart';
import 'package:sahabul/widgets/cards/app_row.dart';
import 'package:sahabul/widgets/cards/booking_card.dart';
import 'package:sahabul/widgets/cards/card_title.dart';
import 'package:sahabul/widgets/cards/incoming_request_card.dart';
import 'package:sahabul/widgets/cards/invitation_card.dart';
import 'package:sahabul/widgets/cards/person_row.dart';
import 'package:sahabul/widgets/cards/pitch_card.dart';
import 'package:sahabul/widgets/cards/player_ad_card.dart';
import 'package:sahabul/widgets/cards/rating_line.dart';
import 'package:sahabul/widgets/cards/rating_summary.dart';
import 'package:sahabul/widgets/cards/record_row.dart';
import 'package:sahabul/widgets/cards/reply_tile.dart';
import 'package:sahabul/widgets/cards/review_card.dart';
import 'package:sahabul/widgets/cards/stars.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/wanted_players_card.dart';
import 'package:sahabul/widgets/filled_icon.dart';
import 'package:sahabul/widgets/layout/line.dart';
import 'package:sahabul/widgets/option_ring.dart';
import 'package:sahabul/widgets/states/small_spinner.dart';
import 'package:sahabul/widgets/text/note_text.dart';

import '../support/screen.dart';

final _today = DateTime.utc(2026, 12, 24);
final _saturday = DateTime.utc(2026, 12, 26, 21);

void main() {
  AppColors colorsOf(WidgetTester tester) => tester.element(find.byType(Scaffold)).colors;

  group('satır', () {
    Future<int> tapsOn(WidgetTester tester, AppRow Function(VoidCallback onTap) build) async {
      var taps = 0;
      await pumpComponent(tester, build(() => taps++));
      await tester.tap(find.byType(AppRow));
      return taps;
    }

    testWidgets('48 yüksekliktedir ve sağında ok vardır', (tester) async {
      final taps = await tapsOn(
        tester,
        (onTap) => AppRow(LucideIcons.user, 'Ad soyad', onTap: onTap, value: 'Can Su'),
      );
      expect(taps, 1);
      expect(tester.getSize(find.byType(AppRow)).height, 48);
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
      expect(find.text('Can Su'), findsOneWidget);
    });

    testWidgets('türüne göre sağdaki simge ve renk değişir', (tester) async {
      final colors = AppColors.light;
      for (final (kind, trailing, color) in [
        (AppRowKind.normal, LucideIcons.chevronRight, colors.text),
        (AppRowKind.noArrow, null, colors.text),
        (AppRowKind.link, null, colors.link),
        (AppRowKind.danger, null, colors.danger),
        (AppRowKind.external, LucideIcons.externalLink, colors.text),
      ]) {
        await pumpComponent(tester, AppRow(LucideIcons.x, 'Satır', kind: kind));
        final icons = [for (final icon in tester.widgetList<Icon>(find.byType(Icon))) icon.icon];
        expect(icons, [LucideIcons.x, ?trailing], reason: kind.name);
        expect(tester.widget<Text>(find.text('Satır')).style!.color, color, reason: kind.name);
      }
    });

    testWidgets('istek sürerken işaret döner ve dokunulmaz', (tester) async {
      final taps = await tapsOn(
        tester,
        (onTap) => AppRow(
          LucideIcons.logOut,
          'Çıkış yap',
          kind: AppRowKind.danger,
          onTap: onTap,
          busy: true,
        ),
      );
      expect(taps, 0);
      expect(tester.getSize(find.byType(SmallSpinner)), const Size.square(24));
    });

    testWidgets('etiketli satırda okun yerinde etiket durur', (tester) async {
      await pumpComponent(
        tester,
        const AppRow(LucideIcons.x, 'Satır', tag: StatusTag('Doldu', StatusTone.neutral)),
      );
      expect(find.text('Doldu'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
    });
  });

  testWidgets('durum etiketinin üç rengi', (tester) async {
    for (final (tone, background, text) in [
      (StatusTone.positive, AppColors.light.infoBox, AppColors.light.link),
      (StatusTone.neutral, AppColors.light.surfaceSecondary, AppColors.light.textSecondary),
      (StatusTone.negative, AppColors.light.surfaceSecondary, AppColors.light.danger),
    ]) {
      await pumpComponent(tester, StatusTag('Etiket', tone));
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(StatusTag), matching: find.byType(DecoratedBox)),
      );
      expect((box.decoration as BoxDecoration).color, background);
      expect(tester.widget<Text>(find.text('Etiket')).style!.color, text);
    }
  });

  testWidgets('FR-46: puan satırı, puan yoksa yalnız "Henüz puan yok"', (tester) async {
    await pumpComponent(tester, const RatingLine(4, 1204));
    expect(find.text('4,0'), findsOneWidget);
    expect(find.text('(1.204 yorum)'), findsOneWidget);

    await pumpComponent(tester, const RatingLine(null, 0));
    expect(find.text('Henüz puan yok'), findsOneWidget);
    expect(find.byType(FilledIcon), findsNothing);
  });

  testWidgets('FR-46: dolu yıldız sayısı ortalamanın tam kısmıdır', (tester) async {
    for (final (average, filled) in [(4.6, 4), (4.9, 4), (5.0, 5), (1.0, 1)]) {
      await pumpComponent(tester, RatingSummary(average, 38));
      final stars = tester.widgetList<FilledIcon>(find.byType(FilledIcon));
      final colors = colorsOf(tester);
      expect(
        [for (final star in stars) star.color],
        [for (var i = 0; i < 5; i++) i < filled ? colors.ratingStar : colors.fieldBorder],
        reason: '$average',
      );
      expect(tester.widget<Stars>(find.byType(Stars)).size, 16);
    }
    expect(find.text('38 yorum'), findsOneWidget);
  });

  group('yorum kartı', () {
    const flag = SizedBox.square(key: ValueKey('bayrak'), dimension: 40);

    ReviewCard review({Widget? flag, VoidCallback? onReply, List<ReplyData> replies = const []}) =>
        ReviewCard(
          'Can Su',
          DateTime.utc(2025, 12, 20),
          4,
          'Zemin güzel.',
          replies,
          today: _today,
          flag: flag,
          onReply: onReply,
        );

    testWidgets('FR-46: yazan, tarih, yorum ve "Cevap yaz"', (tester) async {
      var replies = 0;
      await pumpComponent(tester, review(onReply: () => replies++));
      expect(find.text('Can Su'), findsOneWidget);
      expect(find.text('20 Aralık 2025'), findsOneWidget);
      expect(find.text('Zemin güzel.'), findsOneWidget);
      await tester.tap(find.text('Cevap yaz'));
      expect(replies, 1);

      await pumpComponent(tester, review());
      expect(find.text('Cevap yaz'), findsNothing);
    });

    testWidgets('bayrak kartı yükseltmez, sağ üst iç köşede bütünüyle dokunulur', (tester) async {
      await pumpComponent(tester, review());
      final plainHeight = tester.getSize(find.byType(ReviewCard)).height;

      await pumpComponent(tester, review(flag: flag));
      final card = tester.getRect(find.byType(ReviewCard));
      expect(card.height, plainHeight);
      final area = tester.getRect(find.byKey(flag.key!));
      expect(area.topRight, card.topRight + const Offset(-15, 13));
    });

    testWidgets('FR-47: işletme cevabında etiket vardır; bayraklı kısa cevap 40 yüksektir', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        review(
          replies: [
            ReplyData('Merkez Halı Saha', _saturday, 'Teşekkürler.', isBusiness: true, flag: flag),
            ReplyData('Ali Örgü', _saturday, 'Katılıyorum.'),
          ],
        ),
      );
      expect(find.text('İşletme'), findsOneWidget);
      expect(find.text('26 Aralık'), findsNWidgets(2));
      final reply = tester.getRect(find.byType(ReplyTile).first);
      expect(reply.height, greaterThanOrEqualTo(40));
      expect(tester.getRect(find.byKey(flag.key!)).bottom, lessThanOrEqualTo(reply.bottom));
    });
  });

  testWidgets('rezervasyon kartı tarihi, saati ve tutarı yazar', (tester) async {
    await pumpComponent(
      tester,
      BookingCard(_saturday, 'Merkez Halı Saha', 'A Sahası · Kadıköy', price: 1500),
    );
    for (final text in ['Ara', '26', 'Cmt', '21:00–22:00', '1.500 TL']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('FR-49: ilan kartı kalan yeri ve ücreti, dolu satırda "Doldu" yazar', (tester) async {
    await pumpComponent(
      tester,
      PlayerAdCard(_saturday, 'Merkez Halı Saha', 'A Sahası · Kadıköy', const [
        AdCardRow('Forvet', 'İyi', 2, 150),
        AdCardRow('Defans', 'Orta', 1, 0),
        AdCardRow('Kaleci', 'Orta', 0, 150),
      ]),
    );
    expect(find.text('2 yer · 150 TL'), findsOneWidget);
    expect(find.text('1 yer · Ücretsiz'), findsOneWidget);
    expect(find.textContaining('Forvet · İyi'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Doldu')).style!.color, colorsOf(tester).hint);
  });

  group('saha kartı', () {
    const heart = SizedBox.square(key: ValueKey('kalp'), dimension: 36);

    testWidgets('fiyat kartın altına yaslıdır; ad kalbin altına girmez', (tester) async {
      setScreen(tester, const Size(360, 640));
      var taps = 0;
      await pumpComponent(
        tester,
        PitchCard(
          null,
          const [CardTitle('Merkez Halı Saha ve Spor Tesisleri Kadıköy Şubesi')],
          bottom: const Text('1.000 TL'),
          corner: heart,
          onTap: () => taps++,
        ),
      );
      final card = tester.getRect(find.byType(PitchCard));
      expect(card.height, 104 + 2);
      expect(tester.getRect(find.text('1.000 TL')).bottom, card.bottom - 11);
      final heartArea = tester.getRect(find.byKey(heart.key!));
      expect(heartArea.topRight, card.topRight + const Offset(-7, 7));
      expect(tester.getRect(find.byType(CardTitle)).right, lessThanOrEqualTo(card.right - 11 - 30));
      await tester.tap(find.byType(CardTitle));
      expect(taps, 1);
    });

    testWidgets('soluk kartta kalp soluklaşmaz', (tester) async {
      await pumpComponent(
        tester,
        const PitchCard(null, [CardTitle('Ad')], corner: heart, faded: true),
      );
      Finder opacityOver(Finder child) => find.ancestor(of: child, matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(opacityOver(find.text('Ad'))).opacity, 0.5);
      expect(tester.widget<Opacity>(opacityOver(find.byIcon(LucideIcons.image))).opacity, 0.5);
      expect(opacityOver(find.byKey(heart.key!)), findsNothing);
    });
  });

  testWidgets('kayıt satırının oku yalnız dokunulabiliyorsa vardır', (tester) async {
    await pumpComponent(
      tester,
      RecordRow(LucideIcons.calendar, 'Başlık', 'Açıklama', onTap: () {}),
    );
    expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
    await pumpComponent(tester, const RecordRow(LucideIcons.timer, 'Başlık', 'Açıklama'));
    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
  });

  group('aranan oyuncular kartı', () {
    const rows = [
      WantedRow('Forvet', 'İyi', 150, '2 yer', full: false),
      WantedRow('Kaleci', 'Orta', 0, 'Doldu', full: true),
    ];

    Color? colorOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style!.color;

    testWidgets('halkalı satır seçilir, dolu satır soluktur ve seçilmez', (tester) async {
      final selected = <int>[];
      await pumpComponent(tester, WantedPlayersCard(rows, selected: 0, onSelect: selected.add));
      final colors = colorsOf(tester);
      final rings = find.byType(OptionRing);
      expect(tester.getSize(rings.first), const Size.square(21));
      expect(tester.getRect(find.text('Forvet')).left - tester.getRect(rings.first).right, 12);
      final borders = [
        for (final box in tester.widgetList<Container>(
          find.descendant(of: rings, matching: find.byType(Container)),
        ))
          ((box.decoration! as BoxDecoration).border! as Border).top,
      ];
      expect(
        [for (final border in borders) (border.width, border.color)],
        [(6.5, colors.link), (2.0, colors.border)],
      );
      for (final text in ['Kaleci', 'Orta · Ücretsiz', 'Doldu']) {
        expect(colorOf(tester, text), colors.hint, reason: text);
      }
      expect(colorOf(tester, 'İyi · kişi başı 150 TL'), colors.textMuted);
      expect(colorOf(tester, '2 yer'), colors.link);

      await tester.tap(find.text('Kaleci'));
      await tester.tap(find.text('Forvet'));
      expect(selected, [0]);
    });

    testWidgets('halkasız satır da en az 58 yüksekliktedir', (tester) async {
      await pumpComponent(tester, const Column(children: [WantedPlayersCard(rows)]));
      expect(find.byType(OptionRing), findsNothing);
      // İki satır, aralarındaki çizgi ve kartın iki kenarı.
      expect(tester.getSize(find.byType(WantedPlayersCard)).height, 58 * 2 + 1 + 2);
    });
  });

  testWidgets('gelen istek kartında parçaların arası 10', (tester) async {
    await pumpComponent(
      tester,
      IncomingRequestCard(
        'Can Su',
        'Forvet · İyi için istek',
        onReject: () {},
        onAccept: null,
        note: 'Not',
      ),
    );
    final buttons = tester.getRect(find.byType(SecondaryButtonPair));
    expect(buttons.top - tester.getRect(find.byType(PersonRow)).bottom, 10);
    expect(tester.getRect(find.byType(NoteText)).top - buttons.bottom, 10);
  });

  testWidgets('davet kartında kişi en az 56 yüksekliktedir; yalnız dokunulan kişide ok vardır', (
    tester,
  ) async {
    final tapped = <String>[];
    const tag = StatusTag('Bekliyor', StatusTone.neutral);
    await pumpComponent(
      tester,
      Column(
        children: [
          InvitationCard('1 çalışan aranıyor', 'Kimse kabul etmedi', tag, [
            (name: 'Selin Ak', email: 'selin@example.com', tag: tag, onTap: () => tapped.add('S')),
            (name: 'Can Su', email: 'can@example.com', tag: tag, onTap: null),
          ]),
        ],
      ),
    );
    expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
    final lines = find.descendant(of: find.byType(InvitationCard), matching: find.byType(Line));
    expect(lines, findsNWidgets(2));
    // Çizgiler kartın bir kenarından öbürüne uzar.
    final card = tester.getRect(find.byType(InvitationCard));
    expect(tester.getSize(lines.first).width, card.width - 2);
    expect(card.bottom - 1 - tester.getRect(lines.last).bottom, greaterThanOrEqualTo(56));

    await tester.tap(find.text('selin@example.com'));
    await tester.tap(find.text('can@example.com'));
    expect(tapped, ['S']);
  });
}
