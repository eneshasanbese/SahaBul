import 'package:flutter/widgets.dart';

/// Parçalar arasındaki boşluk; sayfada, pencerede ve satır formunda farklıdır.
///
/// Alt alta dizilen alan çifti ve bölüm başlığı, bulundukları yerin boşluğunu buradan okur.
class PartSpacing extends InheritedWidget {
  const PartSpacing({
    super.key,
    this.gap = defaultGap,
    this.aboveSection = _defaultAboveSection,
    required super.child,
  });

  static const defaultGap = 13.0;
  static const _defaultAboveSection = 9.0;

  final double gap;

  /// Bölüm başlığının üstündeki fazladan boşluk.
  final double aboveSection;

  static double gapOf(BuildContext context) => _maybeOf(context)?.gap ?? defaultGap;

  static double aboveSectionOf(BuildContext context) =>
      _maybeOf(context)?.aboveSection ?? _defaultAboveSection;

  static PartSpacing? _maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType();

  @override
  bool updateShouldNotify(PartSpacing oldWidget) =>
      gap != oldWidget.gap || aboveSection != oldWidget.aboveSection;
}
