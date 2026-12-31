import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';
import '../core/routing/app_routes.dart';
import '../repositories/business_admin_repository.dart';
import '../repositories/complaint_admin_repository.dart';
import '../repositories/notification_repository.dart';
import '../services/api_client.dart';
import 'session_provider.dart';

/// Kişinin türü → menü düğmesinin adresi → sayıyı getiren istek.
typedef BadgeSources = Map<Visitor, Map<String, Future<int> Function(ApiClient api)>>;

/// Uygulamadaki rozetler (docs/05, Alt menü).
final BadgeSources badgeSources = {
  for (final visitor in const [
    Visitor.player,
    Visitor.pendingOwner,
    Visitor.owner,
    Visitor.employee,
  ])
    visitor: {AppRoutes.notifications: (api) => NotificationRepository(api).unreadCount()},
  Visitor.admin: {
    AppRoutes.businesses: (api) => BusinessAdminRepository(api).pendingCount(),
    AppRoutes.complaints: (api) => ComplaintAdminRepository(api).pendingCount(),
  },
};

/// Alt menü düğmelerinin rozet sayıları; anahtarı düğmenin adresidir.
class MenuBadgeProvider extends ChangeNotifier {
  MenuBadgeProvider(this._session, this._api, {required this._sources}) {
    _session.addListener(_clearWhenSessionEnds);
  }

  final SessionProvider _session;
  final ApiClient _api;
  final BadgeSources _sources;
  final _counts = <String, int>{};
  int _lastRefresh = 0;

  int countOf(String path) => _counts[path] ?? 0;

  void setCount(String path, int count) {
    if (countOf(path) == count) return;
    _counts[path] = count;
    notifyListeners();
  }

  /// Sayıları yeniden ister; alınamayan sayı olduğu gibi kalır.
  Future<void> refresh() async {
    final refresh = ++_lastRefresh;
    final token = _session.token;

    Future<void> load(String path, Future<int> Function(ApiClient api) read) async {
      try {
        final count = await read(_api);
        // Bu arada yeniden istendiyse veya oturum değiştiyse cevap eskidir.
        if (refresh == _lastRefresh && token == _session.token) setCount(path, count);
      } on AppError {
        return;
      }
    }

    final sources = _sources[Visitor.of(_session.user)] ?? const {};
    await Future.wait([
      for (final MapEntry(key: path, value: read) in sources.entries) load(path, read),
    ]);
  }

  void _clearWhenSessionEnds() {
    if (_session.user != null || _counts.isEmpty) return;
    _counts.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeListener(_clearWhenSessionEnds);
    super.dispose();
  }
}
