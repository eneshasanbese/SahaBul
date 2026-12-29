import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Ekranın altında sabit duran zemin; `Scaffold.bottomNavigationBar`'a konur.
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: Border(top: BorderSide(color: context.colors.border)),
    child: SafeArea(
      top: false,
      child: ContentWidth(
        child: Padding(padding: const EdgeInsets.fromLTRB(18, 13, 18, 14), child: child),
      ),
    ),
  );
}
