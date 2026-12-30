import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../cards/app_photo.dart';
import '../states/small_spinner.dart';

/// Sahanın fotoğrafları, üç sütunda; ilki kapaktır.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(
    this.photoUrls, {
    super.key,
    required this.onTap,
    required this.onAdd,
    this.uploading = false,
    this.enabled = true,
  });

  static const _columns = 3;
  static const _gap = 8.0;

  final List<String> photoUrls;

  /// Dokunulan fotoğrafın sırasını verir.
  final ValueChanged<int> onTap;

  /// `null` ise "Ekle" kutusu yoktur.
  final VoidCallback? onAdd;

  /// "Ekle"nin yerinde yükleniyor kutusu durur.
  final bool uploading;

  /// Bir işlem sürerken kutulara dokunulmaz.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final boxes = [
      for (final (index, url) in photoUrls.indexed) _photo(context, index, url),
      if (uploading)
        _box(
          ColoredBox(
            color: context.colors.surfaceSecondary,
            child: const Center(child: SmallSpinner()),
          ),
        )
      else if (onAdd != null)
        _addBox(context),
    ];
    return Column(
      spacing: _gap,
      children: [
        for (var start = 0; start < boxes.length; start += _columns)
          Row(
            spacing: _gap,
            children: [
              for (var index = start; index < start + _columns; index++)
                Expanded(child: index < boxes.length ? boxes[index] : const SizedBox.shrink()),
            ],
          ),
      ],
    );
  }

  Widget _photo(BuildContext context, int index, String url) => Semantics(
    button: true,
    label: 'Fotoğraf ${index + 1}',
    child: GestureDetector(
      onTap: enabled ? () => onTap(index) : null,
      child: _box(
        Stack(
          fit: StackFit.expand,
          children: [
            AppPhoto(url),
            if (index == 0) Positioned(left: 6, bottom: 6, child: _coverLabel(context)),
          ],
        ),
      ),
    ),
  );

  Widget _coverLabel(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(6),
    ),
    child: const Text('Kapak', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
  );

  Widget _addBox(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: _box(
        Material(
          type: MaterialType.transparency,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(width: 1.5, color: colors.fieldBorder),
          ),
          child: InkWell(
            onTap: enabled ? onAdd : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.plus, size: 20, color: colors.link),
                Text(
                  'Ekle',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: colors.link),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _box(Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: SizedBox(height: 78, child: child),
  );
}
