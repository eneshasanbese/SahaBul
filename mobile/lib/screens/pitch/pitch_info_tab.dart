import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../models/booking_conflict.dart';
import '../../models/pitch_detail.dart';
import '../../models/pitch_status.dart';
import '../../providers/pitch_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/business/pitch_status_tag.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/cards/status_card.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/sheets/booking_conflicts.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/text/section_title.dart';
import 'pitch_form.dart';
import 'pitch_photos.dart';

/// Saha düzenle'nin Bilgiler sekmesi.
class PitchInfoTab extends StatelessWidget {
  const PitchInfoTab(this.provider, this.pitch, this.guard, {super.key, required this.isOwner});

  final PitchProvider provider;
  final PitchDetail pitch;
  final EditGuard guard;

  /// Yayın durumunu yalnız sahip görür ve değiştirir.
  final bool isOwner;

  @override
  Widget build(BuildContext context) => PitchForm(
    saved: pitch.info,
    guard: guard,
    above: [
      if (isOwner) _statusCard(context),
      RowCard([
        AppRow(
          LucideIcons.star,
          'Yorumlar',
          value: switch (pitch.averageRating) {
            final average? =>
              '${Formats.rating(average)} · ${Formats.count(pitch.reviewCount)} yorum',
            null => 'Henüz puan yok',
          },
          onTap: () => context.push(AppRoutes.pitchReviews(pitch.id)),
        ),
      ]),
      PitchPhotos(provider, pitch.photoIds),
      const SectionTitle('Bilgiler'),
    ],
    button: 'Kaydet',
    onSave: provider.update,
    onSaved: (button) => AppStrip.info(context, 'Değişiklikler kaydedildi.', above: button),
  );

  Widget _statusCard(BuildContext context) => StatusCard(
    PitchStatusTag(pitch.status),
    _statusText,
    row: pitch.status == PitchStatus.unpublished
        ? AppRow(
            LucideIcons.eye,
            'Yayına al',
            kind: AppRowKind.link,
            busy: provider.publishing.busy,
            onTap: () => _publish(Scaffold.of(context).context),
          )
        : AppRow(
            LucideIcons.eyeOff,
            'Yayından kaldır',
            kind: AppRowKind.danger,
            onTap: () => _unpublish(context),
          ),
  );

  String get _statusText => switch (pitch.status) {
    PitchStatus.published => 'Oyuncular sahayı görür ve saat ayırabilir.',
    PitchStatus.hoursMissing when pitch.pricesMissing =>
      'Çalışma saatleri ve fiyatlar girilmeden oyuncular sahayı görmez.',
    PitchStatus.hoursMissing => 'Çalışma saatleri girilmeden oyuncular saat ayıramaz.',
    PitchStatus.pricesMissing => 'Fiyatlar girilmeden oyuncular sahayı görmez.',
    PitchStatus.unpublished => 'Oyuncular sahayı görmez. $_missingText',
  };

  String get _missingText {
    final missing = [
      if (pitch.pricesMissing) 'fiyatlar',
      if (pitch.hoursMissing) 'çalışma saatleri',
    ];
    return missing.isEmpty
        ? 'Fiyatlar ve çalışma saatleri tamam.'
        : 'Eksik: ${missing.join(', ')}.';
  }

  /// [page] ekranın kendisidir; istek sürerken sekme değişse de şerit çıkar.
  Future<void> _publish(BuildContext page) async {
    if (!page.mounted || await provider.publish() || !page.mounted) return;
    if (provider.publishing.error case final error?) {
      AppStrip.error(page, error, onRetry: () => _publish(page));
    }
  }

  Future<void> _unpublish(BuildContext context) async {
    List<BookingConflict>? conflicts;
    await showConfirmSheet(
      context,
      'Saha yayından kaldırılsın mı?',
      'Oyuncular sahayı göremez ve saat ayıramaz, telefon rezervasyonu da girilemez. '
          'Takvim, yorumlar ve bilgiler silinmez.',
      'Yayından kaldır',
      'Vazgeç',
      () async {
        try {
          await provider.unpublish();
        } on ApiError catch (error) {
          if (!error.hasCode('PITCH_HAS_BOOKINGS')) rethrow;
          conflicts = BookingConflict.listOf(error);
        }
        return true;
      },
    );
    if (conflicts case final conflicts? when context.mounted) {
      await showBookingConflicts(
        context,
        'Saha yayından kaldırılamadı',
        'Bu sahada ${conflicts.length} kayıt var. Önce bunlar iptal edilmeli veya bitmeli:',
        conflicts,
      );
    }
  }
}
