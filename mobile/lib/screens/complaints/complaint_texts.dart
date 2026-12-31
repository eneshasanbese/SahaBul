import '../../core/formats.dart';
import '../../core/turkish_text.dart';
import '../../models/ad.dart';
import '../../models/complaint.dart';

/// Şikâyetler'in türe ve sayıya göre değişen yazıları (docs/05 Ekran 24).
abstract final class ComplaintTexts {
  static const alreadyResolved = 'Bu şikâyet zaten sonuçlanmış.';

  static String sheetTitle(ComplaintType type) => '${type.label} şikâyeti';

  static String sectionTitle(ComplaintType type) => 'Şikâyet edilen ${_word(type)}';

  /// "Yorumu kaldır".
  static String remove(ComplaintType type) => switch (type) {
    ComplaintType.review => 'Yorumu kaldır',
    ComplaintType.reply => 'Cevabı kaldır',
    ComplaintType.ad => 'İlanı kaldır',
  };

  /// Aynı içeriğin bekleyen başka şikâyeti yoksa `null`.
  static String? othersWaiting(ComplaintDetail complaint) => switch (complaint.otherPendingCount) {
    0 => null,
    final count =>
      'Bu ${_word(complaint.type)} için ${Formats.count(count)} şikâyet daha bekliyor.',
  };

  static String removalTitle(ComplaintType type) => '${type.label} kaldırılsın mı?';

  static String removalText(ComplaintDetail complaint) => [
    _effect(complaint.content),
    if (complaint.closingCount > 1)
      '${_owner(complaint)} bekleyen ${Formats.count(complaint.closingCount)} şikâyeti '
          'birlikte kapanır.',
    'Bu işlem geri alınamaz.',
  ].join(' ');

  /// [closedCount], kaldırmayla kapanan şikâyetlerin sayısıdır; onay penceresi açıkken
  /// yeni şikâyet gelmiş olabilir.
  static String removed(ComplaintType type, int closedCount) => closedCount > 1
      ? '${type.label} kaldırıldı, ${Formats.count(closedCount)} şikâyet kapandı.'
      : '${type.label} kaldırıldı.';

  static String _effect(ComplaintContent content) => switch (content) {
    ReviewContent() => 'Yorum ve altındaki cevaplar artık görünmez, puanı ortalamadan çıkar.',
    ReplyContent() => 'Cevap artık görünmez. Yorum ve diğer cevaplar kalır.',
    AdContent(:final ad) when ad.status == AdStatus.closed =>
      'İlan zaten kapalı. Kaldırınca ilan sahibi, ilanın yönetici tarafından kaldırıldığını '
          'görür.',
    AdContent() =>
      'İlan kapanır ve cevap bekleyen istekler düşer. Kabul edilmiş oyuncular maça katılmaya '
          'devam eder.',
  };

  static String _owner(ComplaintDetail complaint) => switch (complaint.type) {
    ComplaintType.review when complaint.replyPendingCount > 0 => 'Yorumun ve cevaplarının',
    ComplaintType.review => 'Yorumun',
    ComplaintType.reply => 'Cevabın',
    ComplaintType.ad => 'İlanın',
  };

  static String _word(ComplaintType type) => TurkishText.lower(type.label);
}
