import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('uygulama Türkçe açılır ve Giriş ekranını gösterir', (tester) async {
    await TestApp().pump(tester);

    final login = find.text('Giriş');
    expect(login, findsOneWidget);
    expect(MaterialLocalizations.of(tester.element(login)).copyButtonLabel, 'Kopyala');
  });
}
