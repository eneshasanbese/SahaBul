import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';

/// `Countdown.now`'u testin saatine bağlar: `tester.pump(süre)` onu da ilerletir.
TestClock useTestClock(WidgetTester tester) {
  final clock = TestClock._();
  Countdown.now = () => tester.binding.clock.now().add(clock._skipped);
  addTearDown(() => Countdown.now = DateTime.now);
  return clock;
}

class TestClock {
  TestClock._();

  Duration _skipped = Duration.zero;

  /// Uygulama arkada beklerken geçen süre: saat ilerler, zamanlayıcılar çalışmaz.
  void skip(Duration time) => _skipped += time;
}
