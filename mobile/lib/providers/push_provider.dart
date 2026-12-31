import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/errors/app_error.dart';
import '../core/routing/app_router.dart';
import '../core/routing/app_routes.dart';
import '../models/app_notification.dart';
import '../repositories/notification_repository.dart';
import '../services/push_messaging.dart';
import 'menu_badge_provider.dart';
import 'session_provider.dart';

/// Telefon bildirimleri: izin, FCM anahtarı, gelen ve dokunulan bildirim (FR-56, FR-57).
///
/// Uygulama açıkken bildirim gelince dinleyenlerine haber verir. [PushMessaging] yoksa
/// hiçbir şey yapmaz.
class PushProvider extends ChangeNotifier {
  PushProvider(this._session, this._notifications, this._badges, this._router, this._messaging) {
    final messaging = _messaging;
    if (messaging == null) return;
    _subscriptions = [
      messaging.ids.listen(_saveToken),
      messaging.arrivals.listen((_) => _onArrival()),
      messaging.taps.listen(_onTap),
    ];
    messaging.launchTap().then((data) {
      if (data != null) _onTap(data);
    });
    _session.addListener(_schedule);
    _lifecycle = AppLifecycleListener(onResume: _schedule);
  }

  final SessionProvider _session;
  final NotificationRepository _notifications;
  final MenuBadgeProvider _badges;
  final AppRouter _router;
  final PushMessaging? _messaging;

  List<StreamSubscription<Object?>> _subscriptions = const [];
  AppLifecycleListener? _lifecycle;
  bool _disposed = false;

  bool _connecting = false;

  /// FCM anahtarının kaydedildiği oturum.
  String? _savedSession;

  /// Dokunulan, ekranı henüz açılmamış bildirim.
  NotificationLink? _tapped;

  Visitor get _visitor => Visitor.of(_session.user);

  /// Yöneticiye bildirim gitmez. Oturum belli olana kadar kişi girişsizdir.
  bool get _receives => _visitor != Visitor.guest && _visitor != Visitor.admin;

  /// İzin penceresi ve bildirimin ekranı, kişinin ilk ekranı çizildikten sonra açılır.
  void _schedule() => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (_disposed) return;
      _openTapped();
      _connect();
    })
    ..ensureVisualUpdate();

  /// İzin sorulmadıysa sorar, izin varsa telefonu kaydeder.
  Future<void> _connect() async {
    if (_connecting || !_receives || _savedSession == _session.token) return;
    final messaging = _messaging!;
    _connecting = true;
    var permission = await messaging.permission();
    if (permission == PushPermission.notAsked) permission = await messaging.requestPermission();
    // İzin penceresi açıkken çıkılmış olabilir.
    if (permission == PushPermission.granted && _receives) await messaging.register();
    _connecting = false;
  }

  /// Anahtar, geldiği anda açık olan oturuma yazılır. Kaydedilemezse uygulama öne gelince
  /// yeniden denenir.
  Future<void> _saveToken(String token) async {
    if (!_receives) return;
    final session = _session.token;
    try {
      await _notifications.saveDeviceToken(token);
      _savedSession = session;
    } on AppError {
      return;
    }
  }

  void _onArrival() {
    _badges.refresh();
    notifyListeners();
  }

  void _onTap(Map<String, dynamic> data) {
    _tapped = NotificationLink.fromPush(data);
    _schedule();
  }

  /// Oturum belli olana kadar bekler; oturum yoksa bildirimi unutur.
  void _openTapped() {
    final link = _tapped;
    if (link == null || _session.startState is! Started) return;
    _tapped = null;
    if (!_receives) return;
    _router.openFromHome(link.addressFor(_visitor));
    _markRead(link.notificationId);
  }

  Future<void> _markRead(int id) async {
    try {
      await _notifications.markRead(id);
    } on AppError {
      // Hata görünmez; başka hesaba ait bildirim 404 alır.
    }
    await _badges.refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _session.removeListener(_schedule);
    _lifecycle?.dispose();
    super.dispose();
  }
}
