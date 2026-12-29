import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/form_errors.dart';

void main() {
  test('hata alanına yazılır, alan temizlenince yalnız onunki silinir', () {
    final errors = FormErrors();
    var changes = 0;
    errors.addListener(() => changes++);

    errors.set('name', 'Adını yaz.');
    errors.addAll({'phone': 'Telefon hatalı.', 'email': 'E-posta hatalı.'});
    expect(errors.of('name'), 'Adını yaz.');
    expect(errors.of('phone'), 'Telefon hatalı.');
    expect(changes, 2);

    errors.clear('phone');
    expect(errors.of('phone'), isNull);
    expect(errors.of('email'), 'E-posta hatalı.');
    expect(changes, 3);
  });

  test('replaceAll eski yazıların hepsini siler, bir kez haber verir', () {
    final errors = FormErrors()..addAll({'name': 'Adını yaz.', 'phone': 'Telefon hatalı.'});
    var changes = 0;
    errors.addListener(() => changes++);

    errors.replaceAll({'email': 'E-posta hatalı.'});

    expect(errors.of('name'), isNull);
    expect(errors.of('phone'), isNull);
    expect(errors.of('email'), 'E-posta hatalı.');
    expect(changes, 1);
  });

  test('hatasız alan temizlenince ekran boşuna çizilmez', () {
    final errors = FormErrors();
    var changes = 0;
    errors.addListener(() => changes++);

    errors.clear('name');

    expect(changes, 0);
  });
}
