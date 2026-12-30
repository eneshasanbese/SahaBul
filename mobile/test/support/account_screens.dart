import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/core/routing/screen_builders.dart';

/// Yalnız hesap ekranları. Diğer adresler, istek göndermeyen geçici ekranı açar;
/// hesap testlerinde sayılan istekler böylece yalnız hesap ekranlarınındır.
final accountScreens = {
  for (final path in [
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.passwordReset,
    AppRoutes.account,
  ])
    path: screenBuilders[path]!,
};
