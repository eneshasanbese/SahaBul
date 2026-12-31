import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/paged_provider.dart';
import 'package:sahabul/core/view_state.dart';
import 'package:sahabul/models/complaint.dart';
import 'package:sahabul/models/pitch_review.dart';
import 'package:sahabul/providers/pitch_reviews_provider.dart';
import 'package:sahabul/repositories/complaint_repository.dart';
import 'package:sahabul/repositories/review_repository.dart';

import '../support/review_json.dart';
import '../support/test_app.dart';

void main() {
  /// Yüklenmiş liste, [code] hatasıyla yenilenir.
  Future<PitchReviewsProvider> refreshedWith(String code, int status) async {
    final app = TestApp();
    final provider = PitchReviewsProvider(
      ReviewRepository(app.api),
      ComplaintRepository(app.api),
      4,
    );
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

  group('FR-62: şikâyet', () {
    Map<String, dynamic> review(List<String> replies) => reviewJson(1, {
      'complainable': true,
      'replies': [for (final (index, text) in replies.indexed) replyJson(index, text)],
    });

    /// Yüklenmiş tek yorum: metinleri [replies] olan cevaplarıyla.
    Future<(TestApp, PitchReviewsProvider)> loaded(List<String> replies) async {
      final app = TestApp();
      final provider = PitchReviewsProvider(
        ReviewRepository(app.api),
        ComplaintRepository(app.api),
        4,
      );
      addTearDown(provider.dispose);
      app.fakeApi.reply(200, pitchReviewsJson([review(replies)]));
      await provider.load();
      return (app, provider);
    }

    PitchReview shown(PitchReviewsProvider provider) =>
        (provider.state as DataState<PagedData<PitchReview>>).data.items.single;

    test('şikâyet sürerken yenilenen listedeki yeni cevap kalır', () async {
      final (app, provider) = await loaded(['ilk']);
      final held = app.fakeApi.hold();
      final complaint = provider.complain(1, null, ComplaintReason.spam, null);
      await pumpEventQueue();
      app.fakeApi.reply(
        200,
        pitchReviewsJson([
          review(['ilk', 'yeni']),
        ]),
      );
      await provider.refresh();
      held.reply(204);
      await complaint;

      expect(shown(provider).complained, isTrue);
      expect([for (final reply in shown(provider).replies) reply.text], ['ilk', 'yeni']);
    });

    test('şikâyetten önce başlayan yenilemenin geç cevabı bayrağı boşaltmaz', () async {
      final (app, provider) = await loaded([]);
      final late = app.fakeApi.hold();
      final refresh = provider.refresh();
      await pumpEventQueue();
      app.fakeApi.reply(204);
      await provider.complain(1, null, ComplaintReason.spam, null);
      late.reply(200, pitchReviewsJson([review([])]));
      await refresh;

      expect(shown(provider).complained, isTrue);
    });
  });

  test('FR-64: yenilemede sunucu hatası gelirse eski yorumlar kalır', () async {
    expect((await refreshedWith('INTERNAL', 500)).state, isA<DataState>());
  });
}
