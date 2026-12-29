import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Solunda simge olan bağlantı.
class IconLink extends StatelessWidget {
  const IconLink(this.icon, this.text, this.onTap, {super.key})
    : _iconSize = 18,
      _fontSize = 14,
      _minHeight = 32,
      _verticalPadding = 0;

  /// Yorum kartındaki "Cevap yaz"; dokunma alanı yazının [smallPadding] üstüne ve altına taşar.
  const IconLink.small(this.icon, this.text, this.onTap, {super.key})
    : _iconSize = 16,
      _fontSize = 13,
      _minHeight = 0,
      _verticalPadding = smallPadding;

  static const smallPadding = 8.0;

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final double _iconSize;
  final double _fontSize;
  final double _minHeight;
  final double _verticalPadding;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _minHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: _verticalPadding),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(icon, size: _iconSize, color: context.colors.link),
              Flexible(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: _fontSize,
                    fontWeight: FontWeight.w600,
                    color: context.colors.link,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
