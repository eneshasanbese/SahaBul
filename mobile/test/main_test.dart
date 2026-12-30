import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/main.dart' as app;

void main() {
  // main()'in ilk karesi önceki testin saatini kullanır; bu yüzden dosyada tek testtir.
  testWidgets('API_BASE_URL verilmeden de açılır', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await app.main();
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsWidgets);
  });
}
