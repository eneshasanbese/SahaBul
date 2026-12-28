import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/routing/app_routes.dart';
import '../core/routing/role_menus.dart';
import 'app_menu.dart';

/// Alt menülü ekranların ortak çerçevesi.
class AppShell extends StatelessWidget {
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
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: AppMenu(
      items: RoleMenus.of(visitor),
      selectedPath: currentPath,
      onSelected: (path) => context.go(path),
    ),
  );
}
