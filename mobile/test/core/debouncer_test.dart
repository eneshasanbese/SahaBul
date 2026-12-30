import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/debouncer.dart';

void main() {
  testWidgets('FR-75: yalnız son çağrı, 0,4 saniye sonra çalışır', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final debouncer = Debouncer();
    final calls = <String>[];

    debouncer.run(() => calls.add('ilk'));
    await tester.pump(const Duration(milliseconds: 300));
    debouncer.run(() => calls.add('son'));
    await tester.pump(const Duration(milliseconds: 399));
    expect(calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(calls, ['son']);
  });

  testWidgets('cancel bekleyen çağrıyı atar', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final debouncer = Debouncer();
    var called = false;

    debouncer.run(() => called = true);
    debouncer.cancel();
    await tester.pump(const Duration(seconds: 1));
    expect(called, isFalse);
  });
}
