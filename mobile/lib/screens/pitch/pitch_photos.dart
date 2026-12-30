import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/pitch_provider.dart';
import '../../services/api_client.dart';
import '../../services/photo_picker.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/app_photo.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/pitch/photo_grid.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/section_title.dart';

/// Fotoğraf penceresinde seçilen işlem.
enum _PhotoAction { makeCover, delete }

/// Bilgiler sekmesinin Fotoğraflar bölümü (FR-15).
class PitchPhotos extends StatefulWidget {
  const PitchPhotos(this.provider, this.photoIds, {super.key});

  final PitchProvider provider;
  final List<int> photoIds;

  @override
  State<PitchPhotos> createState() => _PitchPhotosState();
}

class _PitchPhotosState extends State<PitchPhotos> {
  static const _maxPhotos = 5;
  static const _unreadableText = 'Bu fotoğraf açılamadı. Başka bir fotoğraf seç.';

  late final _api = context.read<ApiClient>();

  /// Seçici açıkken "Ekle" yeniden açmaz.
  bool _picking = false;

  Future<void> _add() async {
    if (_picking) return;
    _picking = true;
    final page = Scaffold.of(context).context;
    final provider = widget.provider;
    try {
      final photo = await PhotoPicker.pick();
      if (photo != null && page.mounted) await _upload(page, provider, photo);
    } on UnreadablePhoto {
      if (page.mounted) AppStrip.info(page, _unreadableText);
    } finally {
      _picking = false;
    }
  }

  /// [page] ekranın kendisidir; yükleme sürerken sekme değişse de şerit çıkar.
  static Future<void> _upload(BuildContext page, PitchProvider provider, Uint8List photo) async {
    if (!page.mounted || await provider.addPhoto(photo) || !page.mounted) return;
    switch (provider.photos.error) {
      case null:
        break;
      case final error when error.hasCode('INVALID_PHOTO'):
        AppStrip.info(page, _unreadableText);
      case final error when error.hasCode('PHOTO_LIMIT_REACHED'):
        AppStrip.info(page, 'Bir sahaya en çok $_maxPhotos fotoğraf eklenir.');
      case final error:
        AppStrip.error(
          page,
          error,
          text: 'Fotoğraf yüklenemedi.',
          onRetry: () => _upload(page, provider, photo),
        );
    }
  }

  static Future<void> _makeCover(BuildContext page, PitchProvider provider, int photoId) async {
    if (!page.mounted || await provider.makeCover(photoId) || !page.mounted) return;
    if (provider.photos.error case final error?) {
      AppStrip.error(page, error, onRetry: () => _makeCover(page, provider, photoId));
    }
  }

  Future<void> _open(int index) async {
    final photoId = widget.photoIds[index];
    final action = await showAppSheet<_PhotoAction>(
      context,
      (_) => _PhotoSheet(_api.photoUrl(photoId), isCover: index == 0),
    );
    if (!mounted) return;
    switch (action) {
      case _PhotoAction.makeCover:
        await _makeCover(Scaffold.of(context).context, widget.provider, photoId);
      case _PhotoAction.delete:
        await showConfirmSheet(
          context,
          'Fotoğraf silinsin mi?',
          '',
          'Sil',
          'Vazgeç',
          () => _delete(photoId),
        );
      case null:
        break;
    }
  }

  /// Başka cihazdan silinmiş fotoğraf silinmiş sayılır; liste yenilenir.
  Future<bool> _delete(int photoId) async {
    final provider = widget.provider;
    if (await provider.deletePhoto(photoId)) return true;
    final error = provider.photos.error;
    if (error != null && !error.ownerSuspended && !error.hasCode('NOT_FOUND')) throw error;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final photoIds = widget.photoIds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PartSpacing.gapOf(context),
      children: [
        SectionTitle('Fotoğraflar', trailing: '${photoIds.length}/$_maxPhotos'),
        PhotoGrid(
          [for (final id in photoIds) _api.photoUrl(id, thumbnail: true)],
          onTap: _open,
          onAdd: photoIds.length < _maxPhotos ? _add : null,
          uploading: provider.uploading,
          enabled: !provider.photos.busy,
        ),
      ],
    );
  }
}

class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet(this.url, {required this.isCover});

  final String url;
  final bool isCover;

  @override
  Widget build(BuildContext context) => SheetFrame('Fotoğraf', [
    ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(height: 180, child: AppPhoto(url)),
    ),
    Column(
      children: [
        if (!isCover)
          AppRow(
            LucideIcons.image,
            'Kapak fotoğrafı yap',
            kind: AppRowKind.noArrow,
            onTap: () => Navigator.pop(context, _PhotoAction.makeCover),
          ),
        AppRow(
          LucideIcons.trash2,
          'Fotoğrafı sil',
          kind: AppRowKind.danger,
          onTap: () => Navigator.pop(context, _PhotoAction.delete),
        ),
      ],
    ),
  ]);
}
