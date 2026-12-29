import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';

/// Bulunduğu alanı kaplayan fotoğraf; yoksa veya yüklenemezse resim simgesi.
class AppPhoto extends StatelessWidget {
  const AppPhoto(this.url, {super.key});

  /// Fotoğrafın kaynağı. `CachedNetworkImage` eklentisi testte çalışmadığı için
  /// testler bunu değiştirir.
  static ImageProvider Function(String url) source = CachedNetworkImageProvider.new;

  final String? url;

  @override
  Widget build(BuildContext context) {
    final background = context.colors.surfaceSecondary;
    final noPhoto = ColoredBox(
      color: background,
      child: Center(child: Icon(LucideIcons.image, size: 34, color: context.colors.hint)),
    );
    if (url == null) return noPhoto;
    return Image(
      image: source(url!),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => noPhoto,
      frameBuilder: (_, image, frame, loadedAtOnce) =>
          loadedAtOnce || frame != null ? image : ColoredBox(color: background),
    );
  }
}
