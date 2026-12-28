import 'package:flutter/material.dart';

/// Uygulamanın renkleri; değerleri docs/05'in Temalar tablosundadır.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.link,
    required this.surface,
    required this.listBackground,
    required this.surfaceSecondary,
    required this.border,
    required this.fieldBorder,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.hint,
    required this.infoBox,
    required this.unreadBackground,
    required this.unreadBorder,
    required this.danger,
    required this.badge,
    required this.onBadge,
    required this.ratingStar,
    required this.occupancy1,
    required this.occupancy2,
    required this.occupancy3,
    required this.occupancy4,
    required this.occupancy5,
    required this.onOccupancyHigh,
    required this.snackBackground,
    required this.snackText,
    required this.snackAction,
    required this.brandBackground,
    required this.onBrand,
    required this.segment,
    required this.onSegment,
    required this.brandLine,
  });

  final Color primary;
  final Color onPrimary;
  final Color link;
  final Color surface;
  final Color listBackground;
  final Color surfaceSecondary;
  final Color border;
  final Color fieldBorder;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color hint;
  final Color infoBox;
  final Color unreadBackground;
  final Color unreadBorder;
  final Color danger;
  final Color badge;
  final Color onBadge;
  final Color ratingStar;
  final Color occupancy1;
  final Color occupancy2;
  final Color occupancy3;
  final Color occupancy4;
  final Color occupancy5;
  final Color onOccupancyHigh;
  final Color snackBackground;
  final Color snackText;
  final Color snackAction;
  final Color brandBackground;
  final Color onBrand;
  final Color segment;
  final Color onSegment;
  final Color brandLine;

  static const light = AppColors(
    primary: Color(0xFF12633D),
    onPrimary: Color(0xFFFFFFFF),
    link: Color(0xFF12633D),
    surface: Color(0xFFFFFFFF),
    listBackground: Color(0xFFF5F7F5),
    surfaceSecondary: Color(0xFFEDF1EE),
    border: Color(0xFFDDE4DF),
    fieldBorder: Color(0xFFC4CEC7),
    text: Color(0xFF17211B),
    textSecondary: Color(0xFF3B4A41),
    textMuted: Color(0xFF5C6B62),
    hint: Color(0xFF6B7970),
    infoBox: Color(0xFFE0EEE5),
    unreadBackground: Color(0xFFEAF4EE),
    unreadBorder: Color(0xFFB9D6C5),
    danger: Color(0xFFB3261E),
    badge: Color(0xFFB3261E),
    onBadge: Color(0xFFFFFFFF),
    ratingStar: Color(0xFFB7791F),
    occupancy1: Color(0xFFE3EDE7),
    occupancy2: Color(0xFFBCD8C8),
    occupancy3: Color(0xFF8ABB9F),
    occupancy4: Color(0xFF3F8260),
    occupancy5: Color(0xFF12633D),
    onOccupancyHigh: Color(0xFFFFFFFF),
    snackBackground: Color(0xFF17211B),
    snackText: Color(0xFFEEF4F0),
    snackAction: Color(0xFF5FDA9A),
    brandBackground: Color(0xFF12633D),
    onBrand: Color(0xFFFFFFFF),
    segment: Color(0xFFFFFFFF),
    onSegment: Color(0xFF12633D),
    brandLine: Color(0x47FFFFFF),
  );

  static const dark = AppColors(
    primary: Color(0xFF4CD08A),
    onPrimary: Color(0xFF08140D),
    link: Color(0xFF5FDA9A),
    surface: Color(0xFF18211C),
    listBackground: Color(0xFF101713),
    surfaceSecondary: Color(0xFF222E27),
    border: Color(0xFF2B3931),
    fieldBorder: Color(0xFF475A4F),
    text: Color(0xFFEEF4F0),
    textSecondary: Color(0xFFC6D3CB),
    textMuted: Color(0xFFA3B2A9),
    hint: Color(0xFF93A399),
    infoBox: Color(0xFF1F3A2B),
    unreadBackground: Color(0xFF1C3024),
    unreadBorder: Color(0xFF335843),
    danger: Color(0xFFFF9A92),
    badge: Color(0xFFF2B632),
    onBadge: Color(0xFF1C1606),
    ratingStar: Color(0xFFF2B632),
    occupancy1: Color(0xFF26332C),
    occupancy2: Color(0xFF254B38),
    occupancy3: Color(0xFF2C6A4B),
    occupancy4: Color(0xFF3FA273),
    occupancy5: Color(0xFF4CD08A),
    onOccupancyHigh: Color(0xFF08140D),
    snackBackground: Color(0xFFEEF4F0),
    snackText: Color(0xFF17211B),
    snackAction: Color(0xFF12633D),
    brandBackground: Color(0xFF14301F),
    onBrand: Color(0xFFEEF4F0),
    segment: Color(0xFF4CD08A),
    onSegment: Color(0xFF08140D),
    brandLine: Color(0xBFF2B632),
  );

  // Yalnız iki hazır tema vardır: kopyası üretilmez, ara renk hesaplanmaz.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
