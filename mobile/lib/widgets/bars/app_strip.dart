import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Ekranın altında 4 saniye duran şerit; yenisi eskisinin yerini alır.
///
/// `Scaffold.bottomNavigationBar`'daki alt menünün ve çubukların üstüne
/// kendiliğinden çıkar.
abstract final class AppStrip {
  static const _gap = 12.0;

  /// İşlem hatası. [text] verilmezse hatanın kendi yazısı görünür.
  ///
  /// Oturum düştüyse (401) bir şey göstermez; Giriş açılır ve nedenini o yazar.
  /// Sahip askıdaysa da göstermez; ekran askı görünümüne geçer.
  static void error(
    BuildContext context,
    AppError error, {
    String? text,
    required VoidCallback onRetry,
  }) {
    if (error is ApiError && error.status == HttpStatus.unauthorized) return;
    if (error.ownerSuspended) return;
    _show(context, text ?? error.shortText, onRetry: onRetry);
  }

  /// [above], şeridin üstünde duracağı düğmenin anahtarıdır.
  static void info(BuildContext context, String text, {GlobalKey? above}) =>
      _show(context, text, above: above);

  static void _show(BuildContext context, String text, {VoidCallback? onRetry, GlobalKey? above}) {
    final messenger = ScaffoldMessenger.of(context);
    // Ekranın içindeki SafeArea ölçüleri değiştirir; dışarıdaki context okunur.
    final screen = MediaQuery.of(messenger.context);
    final side = max(0.0, (screen.size.width - ContentWidth.max) / 2) + _gap;
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          dismissDirection: DismissDirection.none,
          elevation: 0,
          backgroundColor: context.colors.snackBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.fromLTRB(side, 0, side, _bottomMargin(screen, above)),
          padding: EdgeInsets.only(left: 16, right: onRetry == null ? 16 : 8),
          content: _StripContent(
            text,
            onRetry: onRetry == null
                ? null
                : () {
                    messenger.removeCurrentSnackBar();
                    onRetry();
                  },
          ),
        ),
      );
  }

  static double _bottomMargin(MediaQueryData screen, GlobalKey? above) {
    final button = above?.currentContext?.findRenderObject();
    if (button is! RenderBox || !button.attached) return _gap;
    final top = button.localToGlobal(Offset.zero).dy;
    // Kaydırılıp ekranın dışında kalan düğmenin yeri kullanılmaz.
    if (top >= screen.size.height) return _gap;
    return screen.size.height - top + _gap - screen.viewPadding.bottom;
  }
}

class _StripContent extends StatelessWidget {
  const _StripContent(this.text, {required this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: context.colors.snackText),
            ),
          ),
        ),
        if (onRetry != null)
          Semantics(
            button: true,
            child: InkWell(
              onTap: onRetry,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      'Yeniden dene',
                      style: Theme.of(context).textTheme.bodyMedium!
                          .copyWith(fontWeight: FontWeight.w700, color: context.colors.snackAction),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
