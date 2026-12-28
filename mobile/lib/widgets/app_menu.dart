import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routing/role_menus.dart';
import '../core/theme/app_colors.dart';
import '../providers/menu_badge_provider.dart';
import 'app_badge.dart';

class AppMenu extends StatelessWidget {
  const AppMenu({
    super.key,
    required this.items,
    required this.selectedPath,
    required this.onSelected,
  });

  static const _height = 62.0;
  static const _maxWidth = 600.0;

  final List<MenuItem> items;
  final String selectedPath;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badges = context.watch<MenuBadgeProvider>();
    return MediaQuery.withNoTextScaling(
      child: Material(
        color: colors.surface,
        shape: Border(top: BorderSide(color: colors.border)),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: _height,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      Expanded(
                        child: _MenuButton(
                          item: item,
                          selected: item.path == selectedPath,
                          badgeCount: badges.countOf(item.path),
                          onTap: () => onSelected(item.path),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.item,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final MenuItem item;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.colors.link : context.colors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(item.icon, size: 21, color: color),
                if (badgeCount > 0) Positioned(left: 13, top: -5, child: AppBadge(badgeCount)),
              ],
            ),
            const SizedBox(height: 3),
            // Geniş yazı tipi kullanan telefonda en uzun yazı küçülerek sığar.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
