import 'package:flutter/widgets.dart';

/// Rol ve durum etiketinin ortak kutusu.
class TagBox extends StatelessWidget {
  const TagBox(
    this.text, {
    super.key,
    required this.background,
    required this.color,
    this.small = false,
  });

  final String text;
  final Color background;
  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
    padding: small
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 1)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(6)),
    child: Text(
      text,
      style: TextStyle(fontSize: small ? 11 : 12, fontWeight: FontWeight.w600, color: color),
    ),
  );
}
