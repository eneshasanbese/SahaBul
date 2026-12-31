import '../../models/complaint.dart';
import 'status_tag.dart';

/// Sonuçlanan şikâyetin durum etiketi (docs/05 Ekran 24).
StatusTag complaintTag(ComplaintResult result) => switch (result) {
  ComplaintResult.contentRemoved => const StatusTag('İçerik kaldırıldı', StatusTone.negative),
  ComplaintResult.rejected => const StatusTag('Reddedildi', StatusTone.neutral),
};
