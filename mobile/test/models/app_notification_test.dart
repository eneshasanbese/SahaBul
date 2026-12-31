import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/app_notification.dart';

import '../support/notification_screen.dart';

void main() {
  test('FR-57: hedefin adresi listede ve telefon bildiriminde aynıdır', () {
    for (final (target, pitchId, visitor, address) in const [
      ('BOOKING', null, Visitor.player, '/bookings/40'),
      ('AD', null, Visitor.player, '/ads/40'),
      ('REVIEW', 3, Visitor.owner, '/pitches/3/reviews'),
      ('BUSINESS', null, Visitor.owner, '/account/business'),
      ('BUSINESS', null, Visitor.pendingOwner, '/business'),
    ]) {
      final fromList = AppNotification.fromJson(
        notificationJson(12, {'targetType': target, 'pitchId': pitchId}),
      ).link;
      final fromPush = NotificationLink.fromPush(pushData(target, pitchId: pitchId?.toString()))!;
      expect(fromList.addressFor(visitor), address);
      expect(fromPush.addressFor(visitor), address);
      expect((fromList.notificationId, fromPush.notificationId), (12, 12));
    }
  });

  test('telefon bildiriminde eksik, bozuk veya tanınmayan değer null döner', () {
    for (final key in ['notificationId', 'targetType', 'targetId']) {
      expect(NotificationLink.fromPush(pushData('BOOKING')..remove(key)), isNull, reason: key);
      expect(NotificationLink.fromPush(pushData('BOOKING')..[key] = 'x'), isNull, reason: key);
    }
    expect(NotificationLink.fromPush(pushData('REVIEW')), isNull);
    expect(NotificationLink.fromPush(pushData('REVIEW', pitchId: 'x')), isNull);
    expect(NotificationLink.fromPush(const {}), isNull);
  });

  test('listede eksik veya tanınmayan değer sunucu hatasıdır', () {
    for (final json in <Object?>[
      null,
      notificationJson(1)..remove('title'),
      notificationJson(1, {'type': 'YENI_TUR'}),
      notificationJson(1, {'targetType': 'YENI_HEDEF'}),
      notificationJson(1, {'targetType': 'REVIEW'}),
      notificationJson(1, {'createdAt': 'dün'}),
    ]) {
      expect(() => AppNotification.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
    }
  });
}
