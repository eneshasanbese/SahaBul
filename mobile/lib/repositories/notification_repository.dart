import '../core/errors/app_error.dart';
import '../models/app_notification.dart';
import '../models/page_result.dart';
import '../services/api_client.dart';

/// Kişinin bildirimleri ve telefonunun FCM anahtarı (`/api/notifications`).
class NotificationRepository {
  const NotificationRepository(this._api);

  static const _path = '/api/notifications';
  static const _pageSize = 20;

  final ApiClient _api;

  /// Yeniden eskiye.
  Future<PageResult<AppNotification>> list(int page) async => PageResult.fromJson(
    await _api.get(_path, query: {'page': page, 'size': _pageSize}),
    AppNotification.fromJson,
  );

  Future<int> unreadCount() async => switch (await _api.get('$_path/unread-count')) {
    {'count': final int count} => count,
    _ => throw const ServerError(),
  };

  Future<void> markRead(int id) => _api.post('$_path/$id/read');

  Future<void> markAllRead() => _api.post('$_path/read-all');

  /// Anahtarı isteği gönderen oturuma yazar; o oturum kapanınca silinir.
  Future<void> saveDeviceToken(String token) =>
      _api.put('$_path/device-token', body: {'token': token});
}
