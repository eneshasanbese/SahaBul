import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/action_state.dart';
import 'package:sahabul/core/errors/app_error.dart';

void main() {
  test('çift dokunuş tek istek gönderir', () async {
    final action = ActionState();
    final request = Completer<void>();
    var sent = 0;
    Future<void> send() {
      sent++;
      return request.future;
    }

    final first = action.run(send);
    expect(action.busy, isTrue);
    expect(await action.run(send), isFalse);
    request.complete();

    expect(await first, isTrue);
    expect(sent, 1);
    expect(action.busy, isFalse);
  });

  test('hata yakalanır, yeni işlem başlayınca silinir', () async {
    final action = ActionState();
    expect(await action.run(() async => throw const ConnectionError()), isFalse);
    expect(action.error, isA<ConnectionError>());
    expect(action.busy, isFalse);

    final retry = action.run(() async {});
    expect(action.error, isNull);
    expect(await retry, isTrue);
  });

  test('her değişiklik dinleyiciye bildirilir', () async {
    final action = ActionState();
    final seen = <bool>[];
    action.addListener(() => seen.add(action.busy));

    await action.run(() async {});

    expect(seen, [true, false]);
  });

  test('ekran kapandıktan sonra gelen cevap ve hata yok sayılır', () async {
    for (final answer in <void Function(Completer<void>)>[
      (request) => request.complete(),
      (request) => request.completeError(const ServerError()),
    ]) {
      final action = ActionState();
      final request = Completer<void>();
      final running = action.run(() => request.future);
      action.dispose();
      answer(request);

      expect(await running, isFalse);
      expect(action.error, isNull);
    }
  });

  test('kapanmış işlem yeniden çalıştırılınca istek gitmez', () async {
    final action = ActionState()..dispose();
    var sent = 0;
    expect(await action.run(() async => sent++), isFalse);
    expect(sent, 0);
  });
}
