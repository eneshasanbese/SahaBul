import '../../models/staff.dart';
import 'status_tag.dart';

/// Davetin durum etiketi (docs/05 Ekran 20).
StatusTag invitationTag(InvitationStatus status) => switch (status) {
  InvitationStatus.open => const StatusTag('Açık', StatusTone.positive),
  InvitationStatus.full => const StatusTag('Doldu', StatusTone.neutral),
  InvitationStatus.expired => const StatusTag('Süresi doldu', StatusTone.neutral),
};

/// Davet edilen kişinin durum etiketi (docs/05 Ekran 20).
StatusTag recipientTag(RecipientStatus status) => switch (status) {
  RecipientStatus.waiting => const StatusTag('Bekliyor', StatusTone.neutral),
  RecipientStatus.notSent => const StatusTag('Kod gitmedi', StatusTone.negative),
  RecipientStatus.locked => const StatusTag('Kod kilitlendi', StatusTone.negative),
  RecipientStatus.accepted => const StatusTag('Kabul etti', StatusTone.positive),
  RecipientStatus.cancelled => const StatusTag('İptal ettin', StatusTone.neutral),
  RecipientStatus.expired => const StatusTag('Süresi doldu', StatusTone.neutral),
  RecipientStatus.full => const StatusTag('Geçersiz', StatusTone.neutral),
};
