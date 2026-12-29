import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/session_user.dart';
import '../../providers/account_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/theme_provider.dart';
import '../../repositories/account_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/account/profile_header.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/text/main_header.dart';
import 'account_sheets.dart';

/// Ekran 5: Hesabım.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final _account = _createProvider();

  AccountProvider _createProvider() {
    final api = context.read<ApiClient>();
    return AccountProvider(
      AccountRepository(api),
      AuthRepository(api),
      context.read<SessionProvider>(),
    );
  }

  @override
  void initState() {
    super.initState();
    _account.refresh();
  }

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await _account.logout();
    if (!mounted) return;
    if (_account.logoutAction.error case final error?) {
      AppStrip.error(
        context,
        error,
        onRetry: () {
          if (mounted) _logout();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((SessionProvider session) => session.user);
    // Oturum kapanınca ekran, Giriş açılana kadar bir an daha durur.
    if (user == null) return const SizedBox.shrink();
    return RefreshOnReturn(
      onReturn: _account.refresh,
      child: Scaffold(
        backgroundColor: context.colors.listBackground,
        body: Column(
          children: [
            const MainHeader('Hesabım'),
            Expanded(
              child: FormBody(gap: 11, [
                ProfileHeader(user.fullName, user.role.label),
                InfoCard([
                  InfoItem('E-posta', user.email),
                  if (user.phone case final phone?) InfoItem('Telefon', Formats.phone(phone)),
                ]),
                if (user.role == UserRole.owner && user.businessApproved) _businessRows(),
                _accountRows(user),
                RowCard([_logoutRow()]),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _businessRows() => RowCard([
    AppRow(LucideIcons.store, 'İşletmem', onTap: () => context.push(AppRoutes.accountBusiness)),
    AppRow(LucideIcons.users, 'Çalışanlar', onTap: () => context.push(AppRoutes.employees)),
  ]);

  Widget _accountRows(SessionUser user) => RowCard([
    // Yöneticinin adı değişmez, telefonu yoktur (FR-08).
    if (user.role != UserRole.admin) ...[
      AppRow(
        LucideIcons.user,
        'Adı değiştir',
        onTap: () => showNameSheet(context, _account, user.fullName),
      ),
      AppRow(
        LucideIcons.smartphone,
        'Telefonu değiştir',
        onTap: () => showPhoneSheet(context, _account, user.phone ?? ''),
      ),
    ],
    AppRow(
      LucideIcons.lock,
      'Parolayı değiştir',
      onTap: () => showPasswordSheet(context, _account),
    ),
    if (user.role == UserRole.player)
      AppRow(
        LucideIcons.mail,
        'Çalışan davetini kabul et',
        onTap: () => context.push(AppRoutes.invitation),
      ),
    AppRow(
      LucideIcons.moon,
      'Tema',
      value: context.select((ThemeProvider theme) => theme.mode.label),
      onTap: () => showThemeSheet(context),
    ),
  ]);

  Widget _logoutRow() => ListenableBuilder(
    listenable: _account,
    builder: (_, _) => AppRow(
      LucideIcons.logOut,
      'Çıkış yap',
      kind: AppRowKind.danger,
      busy: _account.logoutAction.busy,
      onTap: _logout,
    ),
  );
}
