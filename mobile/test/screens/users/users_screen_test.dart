import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/widgets/cards/status_tag.dart';
import 'package:sahabul/widgets/cards/user_card.dart';
import 'package:sahabul/widgets/fields/search_field.dart';
import 'package:sahabul/widgets/states/error_view.dart';
import 'package:sahabul/widgets/states/skeleton_card.dart';
import 'package:sahabul/widgets/states/status_view.dart';
import 'package:sahabul/widgets/text/main_header.dart';

import '../../support/business_json.dart';
import '../../support/form_tester.dart';
import '../../support/staff_screen.dart' show SentRequests;
import '../../support/users_screen.dart';

void main() {
  List<Map<String, dynamic>> users(int from, int count) => [
    for (var id = from; id < from + count; id++) userJson(id),
  ];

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

  void expectStatusView(WidgetTester tester, IconData icon, String title, String text) {
    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect((view.icon, view.title, view.text), (icon, title, text));
    expect(find.byType(SearchField), findsOneWidget);
    expect(find.byType(MainHeader), findsOneWidget);
  }

  group('FR-61: liste', () {
    testWidgets('kartta ad, e-posta, rol ve durum etiketi görünür', (tester) async {
      final app = await startUsers(tester, size: const Size(360, 1200));
      app.fakeApi.reply(
        200,
        pageJson([
          userJson(1),
          userJson(2, {'role': 'OWNER', 'status': 'UNVERIFIED'}),
          userJson(3, {'role': 'EMPLOYEE', 'status': 'PASSIVE'}),
          suspendedJson(4),
          suspendedJson(5, {'status': 'PASSIVE'}),
          suspendedJson(6, {'status': 'UNVERIFIED'}),
        ]),
      );
      app.fakeApi.requests.clear();
      await app.go(tester, AppRoutes.users);

      expect(app.fakeApi.requests.single.query, {'page': 0, 'size': 20});
      expect(tester.widget<SearchField>(find.byType(SearchField)).hint, 'Ad veya e-posta');
      expect(find.text('Kullanıcılar'), findsWidgets);
      expect(
        find.descendant(of: tester.userCard('Kişi 1'), matching: find.text('kisi1@example.com')),
        findsOneWidget,
      );
      List<String> tags(int id) => tester.tagsIn(tester.userCard('Kişi $id'));
      expect(tags(1), ['Oyuncu']);
      expect(tags(2), ['İşletme sahibi', 'Doğrulanmamış']);
      expect(tags(3), ['Çalışan', 'Pasif']);
      for (final id in [4, 5, 6]) {
        expect(tags(id), ['Oyuncu', 'Askıda']);
        expect(tester.toneIn(tester.userCard('Kişi $id')), StatusTone.negative);
      }
      for (final id in [2, 3]) {
        expect(tester.toneIn(tester.userCard('Kişi $id')), StatusTone.neutral);
      }
    });

    testWidgets('aralıklar docs/05\'teki gibidir', (tester) async {
      final app = await openUsers(tester, users(1, 2));
      Rect cardRect(int id) => tester.getRect(tester.userCard('Kişi $id'));
      final search = tester.getRect(find.byType(SearchField));
      expect(search.top - tester.getRect(find.byType(MainHeader)).bottom, 16);
      expect(cardRect(1).top - search.bottom, 10);
      expect(cardRect(2).top - cardRect(1).bottom, 10);

      final tags = tester.getRect(find.byType(UserTags).first);
      final email = tester.getRect(find.text('kisi1@example.com'));
      expect(tags.top - email.bottom, 4);
      expect(tags.left, tester.getRect(find.text('Kişi 1')).left);

      app.fakeApi.reply(200, pageJson(users(1, 2)));
      await tester.searchUsers('kişi');
      final note = tester.getRect(find.text('2 kullanıcı bulundu'));
      expect(note.top - search.bottom, 10);
      expect(cardRect(1).top - note.bottom, 10);
    });

    testWidgets('ikinci sayfa kaydırınca gelir, düşerse "Yeniden dene" yükler', (tester) async {
      final app = await openUsers(tester, users(1, 20), hasNext: true);
      app.fakeApi.offline();
      await scroll(tester, 5000);
      await scroll(tester, 500);
      expect(app.fakeApi.requests.single.query, {'page': 1, 'size': 20});
      expect(find.byType(SearchField), findsOneWidget);
      expect(find.byType(MainHeader), findsOneWidget);
      expect(find.textContaining('Devamı yüklenemedi.', findRichText: true), findsOneWidget);

      app.fakeApi.reply(200, pageJson(users(21, 1), page: 1, totalItems: 21));
      await tester.tapOnText(find.textRange.ofSubstring('Yeniden dene'));
      await tester.pumpAndSettle();
      await scroll(tester, 500);
      expect(tester.userCard('Kişi 21'), findsOneWidget);
    });

    testWidgets('başka menüden dönünce yeri ve arama kalır, arkada yenilenir', (tester) async {
      final app = await openUsers(tester, users(1, 12));
      app.fakeApi.reply(200, pageJson(users(1, 12)));
      await tester.searchUsers('kişi');
      await scroll(tester, 300);
      final scrolled = offset(tester);
      expect(scrolled, greaterThan(200));

      await app.go(tester, AppRoutes.complaints);
      app.fakeApi.requests.clear();
      final held = app.fakeApi.hold();
      app.router.router.go(AppRoutes.users);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNothing);
      expect(find.byType(UserCard), findsWidgets);
      held.reply(
        200,
        pageJson([
          for (final user in users(1, 12)) {...user, 'status': 'PASSIVE'},
        ]),
      );
      await tester.pumpAndSettle();
      expect(offset(tester), scrolled);
      expect(app.fakeApi.requests.single.query['search'], 'kişi');
      expect(tester.tagsIn(find.byType(UserCard).last), ['Oyuncu', 'Pasif']);
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'kişi');

      await app.go(tester, AppRoutes.complaints);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.users);
      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(UserCard), findsWidgets);
    });
  });

  group('FR-64: durumlar', () {
    testWidgets('yüklenirken dört kullanıcı iskeleti durur', (tester) async {
      final app = await startUsers(tester);
      final held = app.fakeApi.hold();
      app.router.router.go(AppRoutes.users);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final skeletons = tester.widgetList<SkeletonCard>(find.byType(SkeletonCard)).toList();
      expect([for (final card in skeletons) card.kind], List.filled(4, SkeletonCardKind.user));
      expect(
        tester.getRect(find.byType(SkeletonCard).first).top -
            tester.getRect(find.byType(SearchField)).bottom,
        10,
      );
      expect(find.byType(SearchField), findsOneWidget);
      held.reply(200, pageJson([]));
      await tester.pumpAndSettle();
      expectStatusView(
        tester,
        LucideIcons.users,
        'Henüz kullanıcı yok',
        'Kayıt olan kişiler burada görünür.',
      );
    });

    testWidgets('bağlantı ve sunucu hatası, "Yeniden dene" ile yüklenir', (tester) async {
      final app = await startUsers(tester);
      app.fakeApi.offline();
      await app.go(tester, AppRoutes.users);
      expect(find.text('Bağlantı kurulamadı'), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);

      app.fakeApi.error('INTERNAL', status: 500);
      await tester.submit('Yeniden dene');
      expect(find.text('Bir sorun oluştu'), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);

      app.fakeApi.reply(200, pageJson(users(1, 1)));
      await tester.submit('Yeniden dene');
      expect(tester.userNames, ['Kişi 1']);
    });

    for (final changes in [
      {'role': 'REFEREE'},
      {'status': 'DELETED'},
      {'suspendedAt': 5},
    ]) {
      testWidgets('beklenmeyen $changes sunucu hatasıdır', (tester) async {
        await openUsers(tester, [userJson(1, changes)]);
        expect(find.text('Bir sorun oluştu'), findsOneWidget);
        expect(find.byType(SearchField), findsOneWidget);
      });
    }
  });

  group('FR-61: arama', () {
    testWidgets('yazma bitince tek istek gider, bulunan sayısı yazar', (tester) async {
      final app = await openUsers(tester, users(1, 1));
      expect(find.textContaining('kullanıcı bulundu'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'bur');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(EditableText), ' burak ');
      await tester.pump(const Duration(milliseconds: 399));
      expect(app.fakeApi.requests, isEmpty);

      final held = app.fakeApi.hold();
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(find.textContaining('kullanıcı bulundu'), findsNothing);
      held.reply(200, pageJson(users(1, 2), totalItems: 1204));
      await tester.pumpAndSettle();
      expect(app.fakeApi.requests.single.query, {'search': 'burak', 'page': 0, 'size': 20});
      expect(find.text('1.204 kullanıcı bulundu'), findsOneWidget);
    });

    testWidgets('boşluk istek göndermez, silinen arama bütün listeyi getirir', (tester) async {
      final app = await openUsers(tester, users(1, 1));
      await tester.searchUsers('   ');
      expect(app.fakeApi.requests, isEmpty);

      app.fakeApi.reply(200, pageJson(users(1, 1)));
      await tester.searchUsers('burak');
      await tester.searchUsers(' burak ');
      expect(app.fakeApi.requests, hasLength(1));

      app.fakeApi.reply(200, pageJson(users(1, 1)));
      await tester.searchUsers('');
      expect(app.fakeApi.requests.last.query, {'page': 0, 'size': 20});
      expect(find.textContaining('kullanıcı bulundu'), findsNothing);
    });

    testWidgets('sonuç yoksa yazısı aramaya göredir', (tester) async {
      final app = await openUsers(tester, []);
      app.fakeApi.reply(200, pageJson([]));
      await tester.searchUsers('yok');
      expectStatusView(
        tester,
        LucideIcons.searchX,
        'Kullanıcı bulunamadı',
        'Adı veya e-postayı kontrol edip yeniden ara.',
      );
      expect(find.textContaining('kullanıcı bulundu'), findsNothing);

      app.fakeApi.reply(200, pageJson([]));
      await tester.searchUsers('');
      expect(find.text('Henüz kullanıcı yok'), findsOneWidget);
    });

    testWidgets('arama değişince liste en üstten başlar', (tester) async {
      final app = await openUsers(tester, users(1, 12));
      await scroll(tester, 300);
      app.fakeApi.reply(200, pageJson(users(1, 12)));
      await tester.searchUsers('kişi');
      expect(offset(tester), 0);
    });

    testWidgets('önceki aramanın geç gelen cevabı yazılmaz', (tester) async {
      final app = await openUsers(tester, users(1, 1));
      final old = app.fakeApi.hold();
      await tester.enterText(find.byType(EditableText), 'ali');
      await tester.pump(const Duration(milliseconds: 400));
      app.fakeApi.reply(200, pageJson(users(2, 1)));
      await tester.searchUsers('burak');
      old.reply(200, pageJson(users(3, 1)));
      await tester.pumpAndSettle();
      expect(tester.userNames, ['Kişi 2']);
    });
  });

  testWidgets('klavye, liste kaydırılınca ve pencere açılınca kapanır', (tester) async {
    final app = await openUsers(tester, users(1, 12));
    await tester.tap(find.byType(SearchField));
    await tester.pumpAndSettle();
    expect(tester.searchFocused, isTrue);
    await scroll(tester, 50);
    expect(tester.searchFocused, isFalse);

    await tester.tap(find.byType(SearchField));
    await tester.pumpAndSettle();
    await tester.openUser('Kişi 3');
    expect(tester.sheetOpen, isTrue);
    expect(tester.searchFocused, isFalse);
    await app.back(tester);
    expect(tester.sheetOpen, isFalse);
    expect(tester.searchFocused, isFalse);
  });

  for (final visitor in [Visitor.player, Visitor.owner, Visitor.employee]) {
    testWidgets('FR-10: ${visitor.name} Kullanıcılar\'ı açamaz', (tester) async {
      final app = await startUsers(tester, visitor: visitor);
      app.fakeApi.requests.clear();
      await app.go(tester, AppRoutes.users);
      expect(app.location, isNot(AppRoutes.users));
      expect(app.fakeApi.sentRequests, isEmpty);
    });
  }
}
