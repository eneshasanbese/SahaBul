import 'package:flutter/widgets.dart';

import '../../core/routing/app_routes.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/body_text.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/text_link.dart';

/// Girişsiz kişi saat ayırmak isteyince açılır (FR-09).
///
/// Seçilen giriş veya kayıt ekranının adresini döndürür; ikisi de [returnTo]'ya
/// geri döner. Vazgeçilirse `null` döner.
Future<String?> showLoginSheet(BuildContext context, {required String returnTo}) =>
    showAppSheet<String>(
      context,
      (context) => SheetFrame(
        'Giriş yap',
        const [BodyText('Saati ayırmak için giriş yapmalısın.')],
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            PrimaryButton('Giriş yap', () => Navigator.pop(context, AppRoutes.loginThen(returnTo))),
            CenteredLine(
              text: 'Hesabın yok mu?',
              link: TextLink(
                'Kayıt ol',
                () => Navigator.pop(context, AppRoutes.registerThen(returnTo)),
              ),
            ),
          ],
        ),
      ),
    );
