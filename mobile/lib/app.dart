import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/menu_badge_provider.dart';
import 'providers/pending_invitation.dart';
import 'providers/push_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/notification_repository.dart';
import 'repositories/province_repository.dart';
import 'services/api_client.dart';
import 'services/push_messaging.dart';
import 'widgets/layout/app_frame.dart';
import 'widgets/session_gate.dart';

class SahaBulApp extends StatelessWidget {
  const SahaBulApp({
    super.key,
    required this.api,
    required this.session,
    required this.theme,
    required this.badges,
    required this.router,
    required this.push,
  });

  static const _turkish = Locale('tr', 'TR');

  final ApiClient api;
  final SessionProvider session;
  final ThemeProvider theme;
  final MenuBadgeProvider badges;
  final AppRouter router;

  /// Telefon bildirimi kurulmamışsa `null`.
  final PushMessaging? push;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: api),
      Provider(create: (_) => ProvinceRepository(api)),
      Provider(create: (_) => PendingInvitation()),
      ChangeNotifierProvider.value(value: session),
      ChangeNotifierProvider.value(value: theme),
      ChangeNotifierProvider.value(value: badges),
      ChangeNotifierProvider(
        // Hiçbir ekran okumasa da izin sorulur ve dokunulan bildirim açılır.
        lazy: false,
        create: (_) => PushProvider(session, NotificationRepository(api), badges, router, push),
      ),
    ],
    child: Consumer<ThemeProvider>(
      builder: (_, theme, _) => MaterialApp.router(
        title: 'SahaBul',
        locale: _turkish,
        supportedLocales: const [_turkish],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        // Flutter'ın renkleri ile AppColors aynı anda değişsin.
        themeAnimationDuration: Duration.zero,
        routerConfig: router.router,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemOverlay(Theme.of(context).brightness),
          child: AppFrame(child: SessionGate(child: child!)),
        ),
      ),
    ),
  );
}
