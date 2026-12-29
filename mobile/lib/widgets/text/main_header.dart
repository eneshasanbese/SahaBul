import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Alt menülü ekranların başlığı; [action] sağdaki bağlantıdır.
class MainHeader extends StatelessWidget {
  const MainHeader(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    child: SafeArea(
      bottom: false,
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    ),
  );
}
