import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';

/// Telefonun bildirim izni.
enum PushPermission { notAsked, granted, denied }

/// Telefon bildirimleri. Hiçbir metodu hata fırlatmaz.
abstract interface class PushMessaging {
  Future<PushPermission> permission();

  /// Android'in izin penceresini açar ve cevabını bekler.
  Future<PushPermission> requestPermission();

  /// Telefonu FCM'ye kaydeder; anahtar [ids]'ten gelir.
  Future<void> register();

  /// Telefonun FCM anahtarı; her [register]'dan sonra ve değişince gelir.
  Stream<String> get ids;

  /// Uygulama açıkken bir bildirim geldi.
  Stream<void> get arrivals;

  /// Uygulama arkadayken dokunulan bildirimin verisi.
  Stream<Map<String, dynamic>> get taps;

  /// Kapalı uygulamayı açan bildirimin verisi; uygulama başka yolla açıldıysa `null`.
  Future<Map<String, dynamic>?> launchTap();
}

class FirebasePushMessaging implements PushMessaging {
  const FirebasePushMessaging._(this._messaging);

  final FirebaseMessaging _messaging;

  /// `google-services.json` olmadan derlenmiş uygulamada `null` döner.
  static Future<PushMessaging?> start() => _quiet(() async {
    await Firebase.initializeApp();
    return FirebasePushMessaging._(FirebaseMessaging.instance);
  }, null);

  @override
  Future<PushPermission> permission() =>
      _quiet(() async => _of(await _messaging.getNotificationSettings()), PushPermission.denied);

  @override
  Future<PushPermission> requestPermission() =>
      _quiet(() async => _of(await _messaging.requestPermission()), PushPermission.denied);

  @override
  Future<void> register() => _quiet(_messaging.register, null);

  @override
  Stream<String> get ids => _messaging.onRegistered;

  @override
  Stream<void> get arrivals => FirebaseMessaging.onMessage;

  @override
  Stream<Map<String, dynamic>> get taps =>
      FirebaseMessaging.onMessageOpenedApp.map((message) => message.data);

  @override
  Future<Map<String, dynamic>?> launchTap() =>
      _quiet(() async => (await _messaging.getInitialMessage())?.data, null);

  static PushPermission _of(NotificationSettings settings) =>
      switch (settings.authorizationStatus) {
        AuthorizationStatus.notDetermined => PushPermission.notAsked,
        AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
        _ => PushPermission.denied,
      };

  /// [action] hata verirse [fallback] döner.
  static Future<T> _quiet<T>(Future<T> Function() action, T fallback) async {
    try {
      return await action();
    } on FirebaseException {
      return fallback;
    } on PlatformException {
      return fallback;
    }
  }
}
