import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/providers/pending_invitation.dart';

void main() {
  late PendingInvitation pending;

  setUp(() => pending = PendingInvitation()..keep(' Calisan@Example.com ', '012345'));

  test('FR-67: harf ve kenar boşluğu farkı aynı e-postadır', () {
    expect(pending.email, 'Calisan@Example.com');
    expect(pending.belongsTo('calisan@example.com'), isTrue);
    expect(pending.belongsTo('  CALISAN@example.com '), isTrue);
    expect(pending.belongsTo('calisan@example.co'), isFalse);
    expect(pending.take(' calisan@EXAMPLE.com'), '012345');
  });

  test('FR-67: başka e-posta kodu alamaz, kod yine de silinir', () {
    expect(pending.take('diger@example.com'), isNull);
    expect(pending.email, isNull);
    expect(pending.take('calisan@example.com'), isNull);
  });

  test('kod bir kez okunur', () {
    expect(pending.take('calisan@example.com'), '012345');
    expect(pending.take('calisan@example.com'), isNull);
    expect(pending.belongsTo('calisan@example.com'), isFalse);
  });

  test('davet yokken hiçbir e-posta eşleşmez', () {
    pending.clear();
    expect(pending.belongsTo('calisan@example.com'), isFalse);
    expect(pending.belongsTo(''), isFalse);
    expect(pending.take(''), isNull);
  });
}
