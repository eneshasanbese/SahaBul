import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/main.dart' as app;

void main() {
  // main()'in ilk karesi önceki testin saatini kullanır; bu yüzden dosyada tek testtir.
  testWidgets('API_BASE_URL verilmeden de açılır', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    // Testte Android tarafı yoktur; cevapsız kanal main()'i bekletir.
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.firebase_core_platform_interface.FirebaseCoreHostApi.initializeCore',
      (_) async => null,
    );
    await app.main();
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsWidgets);
  });
}
