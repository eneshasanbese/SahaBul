import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'brand_spinner.dart';

/// Oturum sorulurken bütün ekranı kaplar.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // Zemin iki temada da koyudur.
    value: AppTheme.systemOverlay(Brightness.dark),
    child: Scaffold(
      backgroundColor: context.colors.brandBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 22,
          children: [
            Text(
              'SahaBul',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: context.colors.onBrand,
              ),
            ),
            const BrandSpinner(),
          ],
        ),
      ),
    ),
  );
}
