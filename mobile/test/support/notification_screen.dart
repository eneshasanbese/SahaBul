import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/providers/menu_badge_provider.dart';
import 'package:sahabul/widgets/notification/day_header.dart';
import 'package:sahabul/widgets/notification/notification_card.dart';
import 'package:sahabul/widgets/states/skeleton_box.dart';

import 'business_json.dart';
import 'fake_api.dart';
import 'fake_push.dart';
import 'screen.dart';
import 'search_screen.dart';
import 'test_app.dart';

const notificationsPath = '/api/notifications';
const unreadCountPath = '/api/notifications/unread-count';
const readAllPath = '/api/notifications/read-all';
const deviceTokenPath = '/api/notifications/device-token';
const readAllLink = 'Tümünü okundu say';

String readPath(int id) => '/api/notifications/$id/read';

/// Backend'in `NotificationResponse` cevabı; [changes] alanları değiştirir. Türkiye'de
/// 27 Aralık 11.00'de gelmiştir.
Map<String, dynamic> notificationJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'type': 'BOOKING_CONFIRMED',
  'title': 'Bildirim $id',
  'body': 'Merkez Halı Saha · A Sahası, Cmt 26 Ara, 21:00',
  'targetType': 'BOOKING',
  'targetId': 40,
  'pitchId': null,
  'read': false,
  'createdAt': '2026-12-27T08:00:00Z',
  ...changes,
};

Map<String, dynamic> readJson(int id, [Map<String, dynamic> changes = const {}]) =>
    notificationJson(id, {'read': true, ...changes});

/// Telefon bildiriminin `data` alanı.
Map<String, dynamic> pushData(String targetType, {String? pitchId}) => {
  'notificationId': '12',
  'targetType': targetType,
  'targetId': '40',
  'pitchId': ?pitchId,
};

extension NotificationAnswers on FakeApi {
  /// Backend'deki bildirimler; [unread] verilmezse listedekilerden sayılır.
  void answerNotifications(
    List<Map<String, dynamic>> items, {
    int? unread,
    bool hasNext = false,
    int? totalItems,
  }) {
    when('GET', notificationsPath, 200, pageJson(items, hasNext: hasNext, totalItems: totalItems));
    answerUnread(unread ?? items.where((item) => item['read'] == false).length);
  }

  void answerUnread(int count) => when('GET', unreadCountPath, 200, {'count': count});

  int countOf(String method, String path) =>
      requests.where((request) => '$request' == '$method $path').length;

  /// Kaydedilen FCM anahtarları ve hangi oturumla gittikleri.
  List<(Object?, String?)> get savedTokens => [
    for (final request in requests)
      if ('$request' == 'PUT $deviceTokenPath')
        ((request.body! as Map)['token'], request.authorization),
  ];
}

/// Bildirimler gerçektir, açılmamıştır; açtığı ekranlar geçicidir. Bugün 27 Aralık 2026
/// pazar, saat 12.00.
Future<TestApp> startNotifications(
  WidgetTester tester, {
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 740),
  double textScale = 1,
  FakePush? push,
}) async {
  setScreen(tester, size, textScale: textScale);
  Countdown.now = () => DateTime.utc(2026, 12, 27, 9);
  addTearDown(resetTime);
  final app = TestApp(
    screens: {AppRoutes.notifications: screenBuilders[AppRoutes.notifications]!},
    badges: badgeSources,
    push: push,
  );
  app.fakeApi
    ..answerNotifications([])
    ..when('PUT', deviceTokenPath, 204);
  await app.pump(tester);
  await app.logIn(tester, visitor);
  return app;
}

/// Bildirimler'i [items] ile açar.
Future<TestApp> openNotifications(
  WidgetTester tester,
  List<Map<String, dynamic>> items, {
  int? unread,
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 740),
  FakePush? push,
}) async {
  final app = await startNotifications(tester, visitor: visitor, size: size, push: push);
  app.fakeApi.answerNotifications(items, unread: unread);
  await app.go(tester, AppRoutes.notifications);
  return app;
}

extension NotificationTester on WidgetTester {
  List<String> get days => [
    for (final header in widgetList<DayHeader>(find.byType(DayHeader))) header.text,
  ];

  /// Ekrandaki bildirimlerin kimliği.
  List<int> get notificationIds => [
    for (final card in widgetList<NotificationCard>(find.byType(NotificationCard)))
      card.notification.id,
  ];

  Set<int> get unreadIds => {
    for (final card in widgetList<NotificationCard>(find.byType(NotificationCard)))
      if (!card.notification.read) card.notification.id,
  };

  Finder card(int id) => find.byWidgetPredicate(
    (widget) => widget is NotificationCard && widget.notification.id == id,
    description: 'bildirim $id',
  );

  Finder inCard(int id, Finder finder) => find.descendant(of: card(id), matching: finder);

  bool get showsSkeleton => find.byType(SkeletonBox).evaluate().isNotEmpty;

  bool get showsReadAll => find.text(readAllLink).evaluate().isNotEmpty;

  Future<void> openNotification(int id) async {
    await tap(card(id));
    await pumpAndSettle();
  }

  Future<void> readAll() async {
    await tap(find.text(readAllLink));
    await pumpAndSettle();
  }

  /// Kare çizildikten sonra başlayan işlerin isteklerini de bekler.
  Future<void> settleAfterFrame() async {
    await pumpAndSettle();
    await pump(const Duration(milliseconds: 100));
    await pumpAndSettle();
  }
}
