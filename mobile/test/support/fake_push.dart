import 'dart:async';

import 'package:sahabul/services/push_messaging.dart';

/// FCM'nin ve Android'in izin penceresinin yerine geçer; çağrıları [calls]'a yazar.
class FakePush implements PushMessaging {
  FakePush({
    this.state = PushPermission.granted,
    this.answer = PushPermission.granted,
    this.launch,
  });

  /// Sorulmamış izin; pencerede [answer] seçilir.
  FakePush.notAsked({PushPermission answer = PushPermission.granted})
    : this(state: PushPermission.notAsked, answer: answer);

  static const token = 'fcm-anahtari';

  /// Telefonun şimdiki izni.
  PushPermission state;

  /// İzin penceresinde seçilecek cevap.
  final PushPermission answer;

  /// Uygulamayı açan bildirimin verisi.
  final Map<String, dynamic>? launch;

  /// Verilirse izin penceresi bu bitene kadar açık kalır.
  Completer<void>? dialog;

  final calls = <String>[];
  final _ids = StreamController<String>.broadcast(sync: true);
  final _arrivals = StreamController<void>.broadcast(sync: true);
  final _taps = StreamController<Map<String, dynamic>>.broadcast(sync: true);

  int count(String call) => calls.where((other) => other == call).length;

  /// FCM'den yeni anahtar gelir.
  void sendId(String token) => _ids.add(token);

  void arrive() => _arrivals.add(null);

  void tap(Map<String, dynamic> data) => _taps.add(data);

  @override
  Future<PushPermission> permission() async {
    calls.add('permission');
    return state;
  }

  @override
  Future<PushPermission> requestPermission() async {
    calls.add('requestPermission');
    await dialog?.future;
    return state = answer;
  }

  @override
  Future<void> register() async {
    calls.add('register');
    sendId(token);
  }

  @override
  Stream<String> get ids => _ids.stream;

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Stream<Map<String, dynamic>> get taps => _taps.stream;

  @override
  Future<Map<String, dynamic>?> launchTap() async => launch;
}
