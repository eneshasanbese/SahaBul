import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../buttons/icon_tap.dart';
import '../cards/app_photo.dart';
import '../layout/content_width.dart';
import 'favorite_button.dart';

/// Ayrıntı ekranının üstünde yana kaydırılan fotoğraflar, geri ve favori düğmesi.
///
/// Durum çubuğunun arkasına uzar. Fotoğraf ekran boyunca, düğmeler içerik genişliğindedir.
class PhotoHeader extends StatefulWidget {
  const PhotoHeader(
    List<String> this.photoUrls, {
    super.key,
    this.favorite = false,
    this.onFavorite,
  });

  /// Saha gelene kadar duran iskelet; geri düğmesi çalışır.
  const PhotoHeader.loading({super.key}) : photoUrls = null, favorite = false, onFavorite = null;

  /// Durum çubuğunun altında kalan yükseklik.
  static const height = 230.0;

  final List<String>? photoUrls;
  final bool favorite;

  /// `null` ise favori düğmesi yoktur.
  final VoidCallback? onFavorite;

  @override
  State<PhotoHeader> createState() => _PhotoHeaderState();
}

class _PhotoHeaderState extends State<PhotoHeader> {
  static const _fromEdge = 14.0;
  static const _buttonSize = 38.0;
  static const _iconSize = 20.0;

  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: statusBar + PhotoHeader.height,
      child: Stack(
        children: [
          Positioned.fill(child: _photos(context)),
          Positioned(
            top: statusBar + _fromEdge,
            left: 0,
            right: 0,
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _fromEdge),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circle(
                      IconTap(
                        LucideIcons.chevronLeft,
                        'Geri',
                        () => Navigator.maybePop(context),
                        size: _iconSize,
                        area: _buttonSize,
                        color: context.colors.text,
                      ),
                    ),
                    if (widget.onFavorite case final onFavorite?)
                      _circle(
                        FavoriteButton(
                          onFavorite,
                          favorite: widget.favorite,
                          size: _iconSize,
                          area: _buttonSize,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(Widget button) => Material(
    color: context.colors.surface,
    shape: const CircleBorder(),
    clipBehavior: Clip.antiAlias,
    child: button,
  );

  Widget _photos(BuildContext context) {
    final urls = widget.photoUrls;
    if (urls == null) return ColoredBox(color: context.colors.surfaceSecondary);
    if (urls.isEmpty) return const AppPhoto(null);
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView(
          onPageChanged: (index) => setState(() => _shown = index),
          children: [
            for (final (index, url) in urls.indexed)
              Semantics(image: true, label: 'Fotoğraf ${index + 1}', child: AppPhoto(url)),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [for (var i = 0; i < urls.length; i++) _dot(shown: i == _shown)],
          ),
        ),
      ],
    );
  }

  Widget _dot({required bool shown}) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: shown ? 1 : 0.5),
    ),
  );
}
