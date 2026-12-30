import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/countdown.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';
import 'package:sahabul/widgets/cards/review_card.dart';

import 'fake_api.dart';
import 'screen.dart';
import 'test_app.dart';

const reviewsPath = '/api/pitches/4/reviews';

/// Yalnız Saha yorumları gerçektir. Bugün 26 Aralık 2026 cumartesidir.
Future<TestApp> startReviews(
  WidgetTester tester, {
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 1000),
}) async {
  setScreen(tester, size);
  Countdown.now = () => DateTime.utc(2026, 12, 26, 9);
  addTearDown(() => Countdown.now = DateTime.now);
  final app = TestApp(screens: {pitchReviewsPath: screenBuilders[pitchReviewsPath]!});
  await app.pump(tester);
  if (visitor == Visitor.guest) {
    await app.go(tester, AppRoutes.pitches);
  } else {
    await app.logIn(tester, visitor);
  }
  return app;
}

/// Saha yorumlarını, [response] gelecek şekilde açar ve isteklerin kaydını boşaltır.
Future<TestApp> openReviews(
  WidgetTester tester,
  Map<String, dynamic> response, {
  Visitor visitor = Visitor.player,
  Size size = const Size(360, 1000),
}) async {
  final app = await startReviews(tester, visitor: visitor, size: size);
  app.fakeApi.reply(200, response);
  await app.push(tester, AppRoutes.pitchReviews(4));
  app.fakeApi.requests.clear();
  return app;
}

extension ReviewTester on WidgetTester {
  List<ReviewCard> get reviews => [...widgetList<ReviewCard>(find.byType(ReviewCard))];

  /// Ekrandaki yorumların yazıları.
  List<String> get comments => [for (final review in reviews) review.text];

  /// [comment] yazılı yorumun "Cevap yaz" bağlantısına basar.
  Future<void> tapReply(String comment) async {
    final link = find.descendant(
      of: find.ancestor(of: find.text(comment), matching: find.byType(ReviewCard)),
      matching: find.text('Cevap yaz'),
    );
    await ensureVisible(link);
    await pumpAndSettle();
    await tap(link);
    await pumpAndSettle();
  }
}

extension RequestLog on FakeApi {
  /// "GET /api/pitches/4/reviews" gibi, geldikleri sırayla.
  List<String> get paths => [for (final request in requests) '$request'];
}
