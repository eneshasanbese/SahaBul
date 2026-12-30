import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/routing/app_routes.dart';
import '../core/routing/role_menus.dart';
import '../providers/menu_badge_provider.dart';
import 'app_menu.dart';
import 'refresh_on_return.dart';

/// Alt menülü ekranların ortak çerçevesi; menünün rozetlerini de yeniler.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.visitor,
    required this.currentPath,
    required this.child,
  });

  final Visitor visitor;
  final String currentPath;
  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshBadges);
    _refreshBadgesAfterFrame();
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Kişinin menüsü değişince bu bileşen baştan kurulur; burada yalnız ekran değişir.
    if (widget.currentPath != oldWidget.currentPath) _refreshBadgesAfterFrame();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshBadges() => context.read<MenuBadgeProvider>().refresh();

  void _refreshBadgesAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _refreshBadges();
  });

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _refreshBadges,
    child: Scaffold(
      body: widget.child,
      bottomNavigationBar: AppMenu(
        items: RoleMenus.of(widget.visitor),
        selectedPath: widget.currentPath,
        onSelected: (path) => context.go(path),
      ),
    ),
  );
}
