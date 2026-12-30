import '../../models/ad.dart';
import 'status_tag.dart';

/// İlanın durum etiketi (docs/05 Ekran 13).
StatusTag adTag(AdStatus status) => switch (status) {
  AdStatus.open => const StatusTag('Açık', StatusTone.positive),
  AdStatus.full => const StatusTag('Doldu', StatusTone.neutral),
  AdStatus.closed => const StatusTag('Kapandı', StatusTone.neutral),
};

/// Katılma isteğinin durum etiketi (docs/05 Ekran 13).
StatusTag requestTag(JoinRequestStatus status, {required bool matchCancelled}) => switch (status) {
  JoinRequestStatus.pending => const StatusTag('Cevap bekliyor', StatusTone.neutral),
  JoinRequestStatus.accepted when matchCancelled => const StatusTag(
    'Maç iptal edildi',
    StatusTone.negative,
  ),
  JoinRequestStatus.accepted => const StatusTag('Kabul edildi', StatusTone.positive),
  JoinRequestStatus.rejected => const StatusTag('Reddedildi', StatusTone.negative),
  JoinRequestStatus.removed => const StatusTag('Çıkarıldın', StatusTone.negative),
  JoinRequestStatus.withdrawn => const StatusTag('Geri çektin', StatusTone.neutral),
  JoinRequestStatus.left => const StatusTag('Vazgeçtin', StatusTone.neutral),
  JoinRequestStatus.dropped => const StatusTag('Sona erdi', StatusTone.neutral),
};
