import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/routing/app_router.dart';
import 'providers/menu_badge_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_client.dart';
import 'services/secure_store.dart';

Future<void> main() async {
  const baseUrl = String.fromEnvironment('API_BASE_URL');
  if (baseUrl.isEmpty) {
    throw StateError('API_BASE_URL verilmedi: --dart-define=API_BASE_URL=<backend adresi>');
  }
  WidgetsFlutterBinding.ensureInitialized();

  const store = SecureStore();
  final theme = ThemeProvider(store);
  await theme.load();
  final session = SessionProvider(store);

  runApp(
    SahaBulApp(
      api: ApiClient(baseUrl: baseUrl, token: () => session.token, onExpired: session.expire),
      session: session,
      theme: theme,
      badges: MenuBadgeProvider(session),
      router: AppRouter(session),
    ),
  );
}
