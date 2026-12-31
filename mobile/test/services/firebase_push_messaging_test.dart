// ignore_for_file: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/services/push_messaging.dart';

/// Paketin Android tarafının yerine sahte kanal konur.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/firebase_messaging');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final calls = <String>[];
  var authorizationStatus = -1;
  Object? launchMessage;
  var broken = false;

  Map<String, Object?> message(Map<String, String> data) => {
    'messageId': 'm1',
    'data': data,
    'notification': {'title': 'Başlık', 'body': 'Açıklama', 'android': <String, Object?>{}},
  };

  Future<void> sendFromAndroid(String method, Object? arguments) async {
    await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
  }

  test('FR-56: Firebase ayarı yokken start() null döner', () async {
    expect(await FirebasePushMessaging.start(), isNull);
  });

  group('Firebase ayarı varken', () {
    late PushMessaging push;

    setUpAll(() async {
      setupFirebaseCoreMocks();
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (broken) throw PlatformException(code: 'x', message: 'SERVICE_NOT_AVAILABLE');
        return switch (call.method) {
          'Messaging#getNotificationSettings' ||
          'Messaging#requestPermission' => {'authorizationStatus': authorizationStatus},
          'Messaging#getInitialMessage' => launchMessage,
          _ => null,
        };
      });
      push = (await FirebasePushMessaging.start())!;
    });

    setUp(() {
      calls.clear();
      broken = false;
      launchMessage = null;
    });

    test('FR-56: Android\'in izin cevapları çevrilir, permission() izin istemez', () async {
      for (final (status, permission) in const [
        (-1, PushPermission.notAsked),
        (0, PushPermission.denied),
        (1, PushPermission.granted),
        (3, PushPermission.denied),
      ]) {
        authorizationStatus = status;
        expect(await push.permission(), permission, reason: '$status');
      }
      expect(calls.toSet(), {'Messaging#getNotificationSettings'});

      calls.clear();
      authorizationStatus = 1;
      expect(await push.requestPermission(), PushPermission.granted);
      expect(calls, ['Messaging#requestPermission']);
    });

    test('FR-56: kayıt anahtar istemez, anahtar ids\'ten gelir', () async {
      final ids = <String>[];
      final subscription = push.ids.listen(ids.add);
      await push.register();
      expect(calls, contains('Messaging#register'));
      expect(calls, isNot(contains('Messaging#getToken')));

      await sendFromAndroid('Messaging#onRegistered', 'fcm-anahtari');
      expect(ids, ['fcm-anahtari']);
      await subscription.cancel();
    });

    test('FR-57: gelen, dokunulan ve uygulamayı açan bildirim ayrıdır', () async {
      var arrivals = 0;
      final taps = <Map<String, dynamic>>[];
      final subscriptions = [push.arrivals.listen((_) => arrivals++), push.taps.listen(taps.add)];

      await sendFromAndroid('Messaging#onMessage', message({'notificationId': '1'}));
      expect(arrivals, 1);
      expect(taps, isEmpty);
      await sendFromAndroid('Messaging#onMessageOpenedApp', message({'notificationId': '2'}));
      expect(arrivals, 1);
      expect(taps, [
        {'notificationId': '2'},
      ]);
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }

      expect(await push.launchTap(), isNull);
      launchMessage = message({'notificationId': '3'});
      expect(await push.launchTap(), {'notificationId': '3'});
    });

    test('hiçbir metot hata fırlatmaz', () async {
      broken = true;
      expect(await push.permission(), PushPermission.denied);
      expect(await push.requestPermission(), PushPermission.denied);
      await push.register();
      expect(await push.launchTap(), isNull);
      expect(calls, hasLength(4));
    });
  });
}
