import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';

import '../support/test_clock.dart';

void main() {
  testWidgets('her saniye azalır, 0 olunca durur', (tester) async {
    useTestClock(tester);
    final countdown = Countdown();
    addTearDown(countdown.dispose);
    final labels = <String>[];
    countdown.addListener(() => labels.add(countdown.label));

    countdown.start(3);
    expect(countdown.seconds, 3);
    await tester.pump(const Duration(seconds: 1));
    expect(countdown.seconds, 2);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));

    expect(countdown.seconds, 0);
    expect(labels, ['0:03', '0:02', '0:01', '0:00']);
  });

  testWidgets('45 saniye 45 adımda biter', (tester) async {
    useTestClock(tester);
    final countdown = Countdown()..start(45);
    addTearDown(countdown.dispose);

    for (var left = 45; left > 0; left--) {
      expect(countdown.seconds, left);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(countdown.seconds, 0);
  });

  testWidgets('dolmamış saniye de sayılır', (tester) async {
    useTestClock(tester);
    final countdown = Countdown()..start(2);
    await tester.pump(const Duration(milliseconds: 1));
    expect(countdown.seconds, 2);
    await tester.pump(const Duration(milliseconds: 1998));
    expect(countdown.seconds, 1);
    countdown.dispose();
  });

  testWidgets('uygulama arkada kalınca geçen süre de düşer', (tester) async {
    final clock = useTestClock(tester);
    final countdown = Countdown()..start(45);
    addTearDown(countdown.dispose);

    clock.skip(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(countdown.seconds, 14);

    clock.skip(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(countdown.seconds, 0);
  });

  testWidgets('yeniden başlatılınca eski süre unutulur', (tester) async {
    useTestClock(tester);
    final countdown = Countdown()..start(5);
    await tester.pump(const Duration(seconds: 2));

    countdown.start(272);
    expect(countdown.label, '4:32');
    await tester.pump(const Duration(seconds: 4));
    expect(countdown.label, '4:28');
    countdown.dispose();
  });

  test('başlamadan önce süre 0:00', () {
    final countdown = Countdown();
    addTearDown(countdown.dispose);
    expect(countdown.seconds, 0);
    expect(countdown.label, '0:00');
  });
}
