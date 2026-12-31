import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/ad.dart';
import 'package:sahabul/models/complaint.dart';
import 'package:sahabul/models/pitch_review.dart';

import '../support/ad_json.dart';
import '../support/complaint_json.dart';
import '../support/review_json.dart';

void main() {
  final serverError = throwsA(isA<ServerError>());

  test('FR-62, 63: türlerin, nedenlerin ve sonuçların backend\'deki adları', () {
    expect([for (final type in ComplaintType.values) type.code], ['REVIEW', 'REPLY', 'AD']);
    expect(
      [for (final reason in ComplaintReason.values) (reason.code, reason.label)],
      [
        ('INSULT', 'Hakaret'),
        ('SPAM', 'Spam'),
        ('MISLEADING', 'Yanıltıcı bilgi'),
        ('OTHER', 'Diğer'),
      ],
    );
    expect(
      [for (final result in ComplaintResult.values) result.code],
      ['CONTENT_REMOVED', 'REJECTED'],
    );
    expect([for (final status in ComplaintStatus.values) status.code], ['PENDING', 'RESOLVED']);
  });

  test('içerik şikâyetin türüne göre okunur', () {
    final review = ComplaintDetail.fromJson(complaintDetailJson(1)).content;
    expect((review as ReviewContent).review.id, 12);
    final reply = ComplaintDetail.fromJson(replyComplaintJson(1)).content as ReplyContent;
    expect((reply.reply.id, reply.review.id), (7, 12));
    final ad = ComplaintDetail.fromJson(adComplaintJson(1, status: 'CLOSED')).content as AdContent;
    expect((ad.ad.id, ad.ad.status, ad.note), (9, AdStatus.closed, null));
  });

  test('kaldırmayla kapanacak sayı bu şikâyeti de sayar', () {
    final complaint = ComplaintDetail.fromJson(
      complaintDetailJson(1, {'otherPendingCount': 2, 'replyPendingCount': 3}),
    );
    expect(complaint.closingCount, 6);
  });

  test('listedeki beklenmeyen veri sunucu hatasıdır', () {
    for (final json in [
      null,
      complaintJson(1, {'type': 'PITCH'}),
      complaintJson(1, {'reason': 'RUDE'}),
      complaintJson(1, resolvedAs('DELETED')),
      complaintJson(1, {'result': 'REJECTED'}),
      complaintJson(1, {'resolvedAt': '2026-12-24T09:00:00Z'}),
      complaintJson(1, {'createdAt': 'dün'}),
      // Notsuz ilanın yerine yazılacak maç saati yok.
      complaintJson(1, {'type': 'AD', 'text': null}),
    ]) {
      expect(() => ComplaintSummary.fromJson(json), serverError, reason: '$json');
    }
  });

  test('ayrıntıdaki beklenmeyen veri sunucu hatasıdır', () {
    for (final json in [
      null,
      complaintDetailJson(1, {'type': 'PITCH'}),
      complaintDetailJson(1, {'review': null}),
      replyComplaintJson(1, {'reply': null}),
      replyComplaintJson(1, {'review': null}),
      adComplaintJson(1, changes: {'ad': null}),
      adComplaintJson(
        1,
        changes: {
          'ad': {'ownerName': 'Örnek Sahip', 'note': null, 'card': adCardJson(9)..remove('status')},
        },
      ),
      complaintDetailJson(1, {'otherPendingCount': null}),
      complaintDetailJson(1, {'result': 'REJECTED'}),
    ]) {
      expect(() => ComplaintDetail.fromJson(json), serverError, reason: '$json');
    }
  });

  test('FR-62: yalnız şikâyet edilen yorumun veya cevabın bayrağı dolar', () {
    final review = PitchReview.fromJson(
      reviewJson(1, {
        'complainable': true,
        'replies': [replyJson(5, 'a', complainable: true), replyJson(6, 'b', complainable: true)],
      }),
    );
    List<(bool, bool)> flags(PitchReview review) => [
      (review.complainable, review.complained),
      for (final reply in review.replies) (reply.complainable, reply.complained),
    ];
    const empty = (true, false);
    const filled = (false, true);
    expect(flags(review), [empty, empty, empty]);
    expect(flags(review.withComplaint()), [filled, empty, empty]);
    expect(flags(review.withComplaint(6)), [empty, empty, filled]);
    expect(flags(review.withComplaint().withComplaint(5)), [filled, filled, empty]);
  });

  test('bayrak alanları gelmezse sunucu hatasıdır', () {
    for (final field in ['complainable', 'complained']) {
      expect(() => PitchReview.fromJson(reviewJson(1)..remove(field)), serverError);
      expect(() => PitchReviewReply.fromJson(replyJson(1, 'a')..remove(field)), serverError);
    }
  });
}
