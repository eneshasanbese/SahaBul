import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/complaint_card.dart';
import 'package:sahabul/widgets/cards/quote_box.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/fields/filter_chips.dart';
import 'package:sahabul/widgets/fields/filter_row.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/app_tabs.dart';
import 'package:sahabul/widgets/text/main_header.dart';

import '../../support/business_json.dart';
import '../../support/complaint_json.dart';
import '../../support/complaint_screens.dart';
import '../../support/form_tester.dart';
import '../../support/search_screen.dart';

void main() {
  List<Map<String, dynamic>> complaints(
    int from,
    int count, [
    Map<String, dynamic> changes = const {},
  ]) => [for (var id = from; id < from + count; id++) complaintJson(id, changes)];

  final rejected = resolvedAs('REJECTED');

  double offset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)),
      )
      .position
      .pixels;

  Future<void> scroll(WidgetTester tester, double distance) async {
    await tester.drag(find.byType(ListView), Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  /// Başlık, sekmeler ve filtre satırı her durumda yerindedir.
  void expectTopParts() {
    expect(find.byType(MainHeader), findsOneWidget);
    expect(find.byType(AppTabs), findsOneWidget);
    expect(find.byType(FilterRow), findsOneWidget);
  }

  void expectEmpty(WidgetTester tester, IconData icon, String title, String text) {
    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect((view.icon, view.title, view.text), (icon, title, text));
    expect(tester.filterNote, '');
    expectTopParts();
  }

  Finder inCard(int id, Finder part) =>
      find.descendant(of: find.byType(ComplaintCard).at(id - 1), matching: part);

  List<String> tagsOf(WidgetTester tester, int id) => [
    for (final tag in tester.widgetList<StatusTag>(inCard(id, find.byType(StatusTag)))) tag.text,
  ];

  (String, String) quoteOf(WidgetTester tester, int id) {
    final quote = tester.widget<QuoteBox>(inCard(id, find.byType(QuoteBox)));
    return (quote.name, quote.text);
  }

  group('FR-63: liste', () {
    testWidgets('bekleyen şikâyetler backend\'in sırasıyla, türü ve nedeniyle görünür', (
      tester,
    ) async {
      final app = await startComplaints(tester, size: const Size(360, 1200));
      app.fakeApi.requests.clear();
      app.fakeApi.reply(
        200,
        pageJson([
          complaintJson(3, {'createdAt': '2026-12-22T21:30:00Z'}),
          complaintJson(1, {'type': 'REPLY', 'reason': 'SPAM'}),
          complaintJson(2, {'type': 'AD', 'reason': 'MISLEADING', 'text': 'Notumuz'}),
          complaintJson(4, {
            'type': 'AD',
            'reason': 'OTHER',
            'text': null,
            'businessName': 'Rıhtım Spor Tesisi',
            'startsAt': '2026-12-26T19:00:00Z',
          }),
        ], totalItems: 1204),
      );
      await app.go(tester, AppRoutes.complaints);

      final request = app.fakeApi.complaintRequests.single;
      expect('$request', 'GET $complaintsPath');
      expect(request.query, {'status': 'PENDING', 'page': 0, 'size': 20});
      expect(tester.widget<AppTabs>(find.byType(AppTabs)).selected, 0);
      expect(tester.filterNote, '1.204 bekleyen şikâyet');
      expect(tester.complaintIds, [3, 1, 2, 4]);

      // Türkiye'de ertesi gündür.
      expect(inCard(1, find.text('23 Aralık')), findsOneWidget);
      expect(inCard(2, find.text('22 Aralık')), findsOneWidget);
      expect(
        [for (var card = 1; card <= 4; card++) tagsOf(tester, card).single],
        ['Yorum', 'Cevap', 'İlan', 'İlan'],
      );
      for (final (index, reason) in ['Hakaret', 'Spam', 'Yanıltıcı bilgi', 'Diğer'].indexed) {
        expect(inCard(index + 1, find.text(reason)), findsOneWidget);
      }
      expect(quoteOf(tester, 1), ('Yazan 3', 'Metin 3'));
      expect(quoteOf(tester, 3), ('Yazan 2', 'Notumuz'));
      expect(quoteOf(tester, 4), ('Yazan 4', 'Rıhtım Spor Tesisi, Cmt 26 Ara, 22:00'));
      expect(inCard(1, find.text('Şikâyet eden: Şikâyetçi 3')), findsOneWidget);
    });

    testWidgets('sonuçlananlarda sonucun tarihi ve etiketi yazar', (tester) async {
      final app = await openComplaints(tester, complaints(1, 1));
      app.fakeApi.reply(
        200,
        pageJson([
          complaintJson(8, resolvedAs('CONTENT_REMOVED')),
          complaintJson(5, rejected),
          complaintJson(6, {'result': 'REJECTED', 'resolvedAt': '2025-12-24T09:00:00Z'}),
        ]),
      );
      await tester.selectTab('Sonuçlanan');
      expect(app.fakeApi.complaintRequests.single.query['status'], 'RESOLVED');
      expect(tester.filterNote, '3 sonuçlanan şikâyet');
      expect(tester.complaintIds, [8, 5, 6]);
      expect(inCard(1, find.text('24 Aralık')), findsOneWidget);
      expect(inCard(3, find.text('24 Aralık 2025')), findsOneWidget);
      expect(tagsOf(tester, 1), ['Yorum', 'İçerik kaldırıldı']);
      expect(tagsOf(tester, 2), ['Yorum', 'Reddedildi']);
      StatusTone tone(int id) =>
          tester.widgetList<StatusTag>(inCard(id, find.byType(StatusTag))).last.tone;
      expect((tone(1), tone(2)), (StatusTone.negative, StatusTone.neutral));
    });

    testWidgets('aralıklar docs/05\'teki gibidir', (tester) async {
      final app = await openComplaints(tester, complaints(1, 2));
      Rect rectOf(Type type) => tester.getRect(find.byType(type).first);
      expect(rectOf(FilterRow).top - rectOf(AppTabs).bottom, 16);
      expect(rectOf(FilterRow).height, 44);
      expect(rectOf(ComplaintCard).top - rectOf(FilterRow).bottom, 10);
      final cards = find.byType(ComplaintCard);
      expect(tester.getRect(cards.last).top - tester.getRect(cards.first).bottom, 10);
      final quote = tester.getRect(find.byType(QuoteBox).first);
      expect(quote.top - tester.getRect(find.byType(StatusTag).first).bottom, 8);

      app.fakeApi.reply(200, pageJson(complaints(1, 2)));
      await tester.openFilter();
      await tester.choose('Yorum');
      expect(rectOf(FilterChips).top - rectOf(FilterRow).bottom, 10);
      expect(rectOf(ComplaintCard).top - rectOf(FilterChips).bottom, 10);
    });

    testWidgets('ikinci sayfa tekrarsız gelir, düşerse "Yeniden dene" yükler', (tester) async {
      final app = await openComplaints(tester, complaints(1, 20), hasNext: true, totalItems: 21);
      app.fakeApi.offline();
      await scroll(tester, 6000);
      await scroll(tester, 500);
      expect(app.fakeApi.complaintRequests.single.query, {
        'status': 'PENDING',
        'page': 1,
        'size': 20,
      });
      expectTopParts();
      expect(find.textContaining('Devamı yüklenemedi.', findRichText: true), findsOneWidget);

      app.fakeApi.reply(200, pageJson(complaints(20, 2), page: 1, totalItems: 21));
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pumpAndSettle();
      await scroll(tester, 800);
      expect(tester.complaintCard(20), findsOneWidget);
      expect(tester.complaintCard(21), findsOneWidget);
    });

    testWidgets('sekmelerin kaydırma yeri karışmaz; dönünce kalır ve arkada yenilenir', (
      tester,
    ) async {
      final app = await openComplaints(tester, complaints(1, 12));
      await scroll(tester, 400);
      final pendingOffset = offset(tester);
      expect(pendingOffset, greaterThan(300));

      app.fakeApi.reply(200, pageJson(complaints(31, 12, rejected)));
      await tester.selectTab('Sonuçlanan');
      expect(offset(tester), 0);
      await scroll(tester, 150);
      final resolvedOffset = offset(tester);

      app.fakeApi.requests.clear();
      app.fakeApi.reply(200, pageJson(complaints(1, 12)));
      await tester.selectTab('Bekleyen');
      expect(offset(tester), pendingOffset);
      expect(app.fakeApi.complaintRequests.single.query['status'], 'PENDING');

      app.fakeApi.reply(200, pageJson(complaints(31, 12, rejected)));
      await tester.selectTab('Sonuçlanan');
      expect(offset(tester), resolvedOffset);

      // Başka menüden dönünce yalnız açık sekme, iskelet çıkmadan yenilenir.
      await app.go(tester, AppRoutes.users);
      app.fakeApi.requests.clear();
      final held = app.fakeApi.hold();
      app.router.router.go(AppRoutes.complaints);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNothing);
      held.reply(200, pageJson(complaints(31, 12, rejected), totalItems: 40));
      await tester.pumpAndSettle();
      expect(app.fakeApi.complaintRequests.single.query['status'], 'RESOLVED');
      expect(offset(tester), resolvedOffset);
      expect(tester.filterNote, '40 sonuçlanan şikâyet');
    });
  });

  group('FR-63: tür filtresi', () {
    testWidgets('seçilen tür istekte, notta, rozette ve etikettedir; liste en üstten başlar', (
      tester,
    ) async {
      final app = await openComplaints(tester, complaints(1, 12));
      await scroll(tester, 400);
      await tester.openFilter();
      expect(tester.sheetTitle, 'Türe göre filtrele');
      expect(tester.options, ['Bütün türler', 'Yorum', 'Cevap', 'İlan']);
      expect(tester.selectedReason, 'Bütün türler');

      app.fakeApi.reply(200, pageJson(complaints(1, 12, {'type': 'REPLY'}), totalItems: 1204));
      await tester.choose('Cevap');
      expect(app.fakeApi.complaintRequests.single.query, {
        'status': 'PENDING',
        'type': 'REPLY',
        'page': 0,
        'size': 20,
      });
      expect(tester.filterNote, '1.204 şikâyet bulundu');
      expect(tester.filterCount, 1);
      expect(tester.widget<FilterChips>(find.byType(FilterChips)).items.single.text, 'Cevap');
      expect(offset(tester), 0);

      await tester.openFilter();
      expect(tester.selectedReason, 'Cevap');
    });

    testWidgets('kapalı sekme, seçilince eski filtrenin kartları görünmeden yüklenir', (
      tester,
    ) async {
      final app = await openComplaints(tester, complaints(1, 1));
      app.fakeApi.reply(200, pageJson(complaints(31, 1, rejected)));
      await tester.selectTab('Sonuçlanan');
      app.fakeApi.reply(200, pageJson(complaints(41, 1, {...rejected, 'type': 'AD'})));
      await tester.openFilter();
      await tester.choose('İlan');
      expect(tester.filterNote, '1 şikâyet bulundu');

      app.fakeApi.requests.clear();
      final held = app.fakeApi.hold();
      await tester.tap(find.text('Bekleyen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(ComplaintCard), findsNothing);
      expect(find.byType(SkeletonCard), findsWidgets);
      expect(tester.filterCount, 1);
      held.reply(200, pageJson(complaints(51, 1, {'type': 'AD'})));
      await tester.pumpAndSettle();
      expect(app.fakeApi.complaintRequests.single.query, {
        'status': 'PENDING',
        'type': 'AD',
        'page': 0,
        'size': 20,
      });
      expect(tester.complaintIds, [51]);
    });

    for (final (name, remove) in <(String, Future<void> Function(WidgetTester))>[
      (
        '"Bütün türler"',
        (tester) async {
          await tester.openFilter();
          await tester.choose('Bütün türler');
        },
      ),
      (
        'filtre etiketi',
        (tester) async {
          await tester.tap(
            find.descendant(of: find.byType(FilterChips), matching: find.text('Yorum')),
          );
          await tester.pumpAndSettle();
        },
      ),
    ]) {
      testWidgets('$name filtreyi kaldırır', (tester) async {
        final app = await openComplaints(tester, complaints(1, 1));
        app.fakeApi.reply(200, pageJson(complaints(2, 1)));
        await tester.openFilter();
        await tester.choose('Yorum');
        app.fakeApi.reply(200, pageJson(complaints(1, 3)));
        await remove(tester);
        expect(app.fakeApi.complaintRequests.last.query, {
          'status': 'PENDING',
          'page': 0,
          'size': 20,
        });
        expect(find.byType(FilterChips), findsNothing);
        expect((tester.filterCount, tester.filterNote), (0, '3 bekleyen şikâyet'));
      });
    }

    testWidgets('seçmeden kapatmak ve aynı türü seçmek istek göndermez', (tester) async {
      final app = await openComplaints(tester, complaints(1, 1));
      app.fakeApi.reply(200, pageJson(complaints(2, 1)));
      await tester.openFilter();
      await tester.choose('Yorum');
      app.fakeApi.requests.clear();

      await tester.openFilter();
      await app.back(tester);
      await tester.openFilter();
      await tester.choose('Yorum');
      expect(app.fakeApi.complaintRequests, isEmpty);
      expect(tester.complaintIds, [2]);
      expect(tester.filterCount, 1);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken dört şikâyet iskeleti durur, sayı yazmaz', (tester) async {
      final app = await startComplaints(tester);
      final held = app.fakeApi.hold();
      app.router.router.go(AppRoutes.complaints);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final skeletons = tester.widgetList<SkeletonCard>(find.byType(SkeletonCard));
      expect([for (final card in skeletons) card.kind], List.filled(4, SkeletonCardKind.complaint));
      expect(
        tester.getRect(find.byType(SkeletonCard).first).top -
            tester.getRect(find.byType(FilterRow)).bottom,
        10,
      );
      expect(tester.filterNote, '');
      expectTopParts();
      held.reply(200, pageJson([]));
      await tester.pumpAndSettle();
      expectEmpty(
        tester,
        LucideIcons.flag,
        'Bekleyen şikâyet yok',
        'Yeni şikâyetler burada görünür.',
      );
    });

    testWidgets('sonuçlanan ve filtreli boş listenin kendi yazısı vardır', (tester) async {
      final app = await openComplaints(tester, []);
      app.fakeApi.reply(200, pageJson([]));
      await tester.selectTab('Sonuçlanan');
      expectEmpty(
        tester,
        LucideIcons.flag,
        'Henüz sonuçlanan şikâyet yok',
        'Kapattığın şikâyetler burada görünür.',
      );
      for (final tab in ['Sonuçlanan', 'Bekleyen']) {
        app.fakeApi.reply(200, pageJson([]));
        if (tab == 'Bekleyen') {
          await tester.selectTab(tab);
        } else {
          await tester.openFilter();
          await tester.choose('İlan');
        }
        expectEmpty(
          tester,
          LucideIcons.searchX,
          'Uygun şikâyet bulunamadı',
          'Filtreyi değiştirip yeniden dene.',
        );
      }
    });

    testWidgets('bağlantı ve sunucu hatası, "Yeniden dene" ile yüklenir', (tester) async {
      final app = await startComplaints(tester);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.complaints);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      expectTopParts();

      app.fakeApi.error('INTERNAL', status: 500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      expectTopParts();

      app.fakeApi.reply(200, pageJson(complaints(1, 1)));
      await tester.submit('Yeniden dene');
      expect(tester.complaintIds, [1]);
    });

    testWidgets('tanınmayan değer sunucu hatasıdır', (tester) async {
      await openComplaints(tester, complaints(1, 1, {'type': 'PITCH'}));
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
    });
  });

  for (final visitor in [Visitor.player, Visitor.owner, Visitor.employee]) {
    testWidgets('FR-10: ${visitor.name} Şikâyetler\'i açamaz', (tester) async {
      final app = await startComplaints(tester, visitor: visitor);
      app.fakeApi.requests.clear();
      await app.go(tester, AppRoutes.complaints);
      expect(app.location, isNot(AppRoutes.complaints));
      expect(app.fakeApi.requests, isEmpty);
    });
  }
}
