import '../core/errors/app_error.dart';
import '../core/routing/app_routes.dart';
import 'json_time.dart';

/// Bildirimi doğuran olay (FR-58).
enum NotificationType {
  bookingConfirmed('BOOKING_CONFIRMED'),
  bookingCancelled('BOOKING_CANCELLED'),
  refundIssued('REFUND_ISSUED'),
  reviewReplied('REVIEW_REPLIED'),
  joinRequestReceived('JOIN_REQUEST_RECEIVED'),
  participantLeft('PARTICIPANT_LEFT'),
  joinRequestAccepted('JOIN_REQUEST_ACCEPTED'),
  joinRequestRejected('JOIN_REQUEST_REJECTED'),
  participantRemoved('PARTICIPANT_REMOVED'),
  adCancelled('AD_CANCELLED'),
  newBooking('NEW_BOOKING'),
  bookingCancelledForBusiness('BOOKING_CANCELLED_FOR_BUSINESS'),
  applicationDecided('APPLICATION_DECIDED'),
  newReview('NEW_REVIEW');

  const NotificationType(this.code);

  /// Backend'deki adı.
  final String code;

  /// Tanınmayan adda [ServerError] fırlatır.
  static NotificationType fromCode(String code) =>
      values.firstWhere((type) => type.code == code, orElse: () => throw const ServerError());
}

enum _Target {
  booking('BOOKING'),
  ad('AD'),
  review('REVIEW'),
  business('BUSINESS');

  const _Target(this.code);

  final String code;
}

/// Bildirime dokununca açılan ekran; listede de telefon bildiriminde de aynıdır (FR-57).
class NotificationLink {
  const NotificationLink._(this.notificationId, this._target, this._targetId, this._pitchId);

  /// Telefon bildiriminin `data` alanı; değerlerin hepsi yazıdır. Eksik veya tanınmayan
  /// değerde `null` döner.
  static NotificationLink? fromPush(Map<String, dynamic> data) {
    int? number(String key) => switch (data[key]) {
      final String text => int.tryParse(text),
      _ => null,
    };

    final notificationId = number('notificationId');
    final targetId = number('targetId');
    if (notificationId == null || targetId == null) return null;
    return _of(notificationId, data['targetType'], targetId, number('pitchId'));
  }

  static NotificationLink? _of(int notificationId, Object? type, int targetId, int? pitchId) {
    final target = _Target.values.where((target) => target.code == type).firstOrNull;
    // Saha yorumları ekranı sahanın kimliğiyle açılır.
    if (target == null || (target == _Target.review && pitchId == null)) return null;
    return NotificationLink._(notificationId, target, targetId, pitchId);
  }

  final int notificationId;
  final _Target _target;
  final int _targetId;
  final int? _pitchId;

  String addressFor(Visitor visitor) => switch (_target) {
    _Target.booking => AppRoutes.booking(_targetId),
    _Target.ad => AppRoutes.ad(_targetId),
    _Target.review => AppRoutes.pitchReviews(_pitchId!),
    _Target.business =>
      visitor == Visitor.pendingOwner ? AppRoutes.business : AppRoutes.accountBusiness,
  };
}

/// Listedeki bildirim; backend'in `NotificationResponse` cevabı.
class AppNotification {
  const AppNotification({
    required this.link,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory AppNotification.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'type': final String type,
      'title': final String title,
      'body': final String body,
      'targetType': final String targetType,
      'targetId': final int targetId,
      'pitchId': final int? pitchId,
      'read': final bool read,
      'createdAt': final String createdAt,
    } =>
      AppNotification(
        link:
            NotificationLink._of(id, targetType, targetId, pitchId) ?? (throw const ServerError()),
        type: NotificationType.fromCode(type),
        title: title,
        body: body,
        read: read,
        createdAt: readTime(createdAt),
      ),
    _ => throw const ServerError(),
  };

  final NotificationLink link;
  final NotificationType type;

  /// Başlık ve açıklama backend'de yazılır.
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  int get id => link.notificationId;

  AppNotification asRead() => AppNotification(
    link: link,
    type: type,
    title: title,
    body: body,
    read: true,
    createdAt: createdAt,
  );
}
