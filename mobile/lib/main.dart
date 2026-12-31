import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/api_base_url.dart';
import 'core/routing/app_router.dart';
import 'providers/menu_badge_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_client.dart';
import 'services/push_messaging.dart';
import 'services/secure_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const store = SecureStore();
  final theme = ThemeProvider(store);
  await theme.load();
  final session = SessionProvider(store);
  final api = ApiClient(baseUrl: apiBaseUrl, token: () => session.token, onExpired: session.expire);

  final push = await FirebasePushMessaging.start();

  runApp(
    SahaBulApp(
      api: api,
      session: session,
      theme: theme,
      badges: MenuBadgeProvider(session, api, sources: badgeSources),
      router: AppRouter(session),
      push: push,
    ),
  );
}
