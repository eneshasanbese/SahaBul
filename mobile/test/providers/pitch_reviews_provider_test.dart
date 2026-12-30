import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/view_state.dart';
import 'package:sahabul/providers/pitch_reviews_provider.dart';
import 'package:sahabul/repositories/review_repository.dart';

import '../support/review_json.dart';
import '../support/test_app.dart';

void main() {
  /// Yüklenmiş liste, [code] hatasıyla yenilenir.
  Future<PitchReviewsProvider> refreshedWith(String code, int status) async {
    final app = TestApp();
    final provider = PitchReviewsProvider(ReviewRepository(app.api), 4);
    addTearDown(provider.dispose);
    app.fakeApi
      ..reply(200, pitchReviewsJson([reviewJson(1)]))
      ..error(code, status: status);
    await provider.load();
    await provider.refresh();
    return provider;
  }

  for (final (code, status) in const [('NOT_FOUND', 404), ('OWNER_SUSPENDED', 403)]) {
    test('FR-70: yenilemede $code gelirse eski yorumlar kalkar', () async {
      final provider = await refreshedWith(code, status);
      final state = provider.state;
      expect(state, isA<ErrorState>());
      expect((state as ErrorState).error, isA<ApiError>().having((e) => e.code, 'code', code));
    });
  }

  test('FR-64: yenilemede sunucu hatası gelirse eski yorumlar kalır', () async {
    expect((await refreshedWith('INTERNAL', 500)).state, isA<DataState>());
  });
}
