import 'dart:math';

import '../core/action_state.dart';
import '../core/errors/app_error.dart';
import '../core/paged_provider.dart';
import '../core/routing/app_routes.dart';
import '../core/view_state.dart';
import '../models/app_notification.dart';
import '../models/page_result.dart';
import '../repositories/notification_repository.dart';
import 'menu_badge_provider.dart';

/// Kişinin bildirimleri ve okunmuş yapma (FR-57).
class NotificationsProvider extends PagedProvider<AppNotification> {
  NotificationsProvider(this._notifications, this._badges);

  final NotificationRepository _notifications;
  final MenuBadgeProvider _badges;

  /// "Tümünü okundu say"ın durumu.
  final readingAll = ActionState();

  /// Süren okunmuş istekleri.
  Future<void> _reading = Future.value();

  /// Okunmamış bildirim henüz yüklenmemiş sayfada olabilir; rozetin sayısı da gelmemiş
  /// olabilir.
  bool get hasUnread => _items.isNotEmpty && (_unreadCount > 0 || _items.any((item) => !item.read));

  int get _unreadCount => _badges.countOf(AppRoutes.notifications);

  List<AppNotification> get _items => switch (state) {
    DataState(:final data) => data.items,
    _ => const [],
  };

  /// Süren okunmuş isteğini bekler; yoksa ekrana hızlı dönen kişi, dokunduğu bildirimi
  /// yine okunmamış görürdü.
  @override
  Future<PageResult<AppNotification>> fetchPage(int page) async {
    await _reading;
    return _notifications.list(page);
  }

  @override
  Object idOf(AppNotification item) => item.id;

  /// Bildirim hemen okunmuş görünür. İstek düşerse hata çıkmaz; liste yenilenince bildirim
  /// yine okunmamış görünür.
  void markRead(AppNotification notification) {
    if (notification.read) return;
    replace(notification.asRead());
    _setUnreadCount(max(0, _unreadCount - 1));
    _reading = Future.wait([_reading, _sendRead(notification.id)]);
  }

  Future<void> _sendRead(int id) async {
    try {
      await _notifications.markRead(id);
    } on AppError {
      // Rozet yine yenilenir.
    }
    _badges.refresh();
  }

  Future<bool> markAllRead() => readingAll.run(() async {
    await _notifications.markAllRead();
    _items.where((item) => !item.read).map((item) => item.asRead()).forEach(replace);
    _setUnreadCount(0);
    _badges.refresh();
    refresh();
  });

  void _setUnreadCount(int count) => _badges.setCount(AppRoutes.notifications, count);

  @override
  void dispose() {
    readingAll.dispose();
    super.dispose();
  }
}
