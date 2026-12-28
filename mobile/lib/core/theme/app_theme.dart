import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  /// Durum ve hareket çubuğunun simgeleri; karanlık temada açık renktir.
  static SystemUiOverlayStyle systemOverlay(Brightness theme) {
    final icons = theme == Brightness.dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme.fromSeed(seedColor: colors.primary, brightness: brightness).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.text,
      error: colors.danger,
    );
    final base = ThemeData(brightness: brightness, colorScheme: scheme);
    return base.copyWith(
      extensions: [colors],
      scaffoldBackgroundColor: colors.surface,
      iconTheme: IconThemeData(size: 20, color: colors.text),
      textTheme: base.textTheme.copyWith(
        bodyMedium: base.textTheme.bodyMedium!.copyWith(
          fontSize: 14,
          height: 1.45,
          letterSpacing: 0,
          color: colors.text,
        ),
      ),
    );
  }
}
