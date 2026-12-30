import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/user_summary.dart';
import '../../providers/users_provider.dart';
import '../../repositories/user_admin_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/user_card.dart';
import '../../widgets/fields/search_field.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/main_header.dart';
import '../../widgets/text/note_text.dart';
import 'user_sheet.dart';
import 'user_texts.dart';

/// Ekran 23: Kullanıcılar (FR-61).
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  static const _gap = 10.0;

  late final UsersProvider _users;
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _users = UsersProvider(UserAdminRepository(context.read<ApiClient>()))..load();
    _query.addListener(() => _users.searchChanged(_query.text));
  }

  @override
  void dispose() {
    _query.dispose();
    _users.dispose();
    super.dispose();
  }

  /// Askıya alma onayı, kullanıcı penceresinin yerine açılır. İstek hata alıp pencere işlem
  /// yapılmadan kapandıysa liste yenilenir; işlem kaydolmuş olabilir.
  Future<void> _open(UserSummary user) async {
    // Yoksa pencere kapanınca arama alanının klavyesi geri gelir.
    FocusManager.instance.primaryFocus?.unfocus();
    UserSummary? changed;
    var failed = false;
    Future<void> run(Future<UserSummary> Function(int id) action) async {
      try {
        changed = await action(user.id);
      } on AppError {
        failed = true;
        rethrow;
      }
    }

    final suspend = await showUserSheet(context, user, () => run(_users.reactivate));
    if (!mounted) return;
    if (suspend) {
      await showConfirmSheet(
        context,
        '${user.fullName} askıya alınsın mı?',
        UserTexts.suspend(user),
        'Hesabı askıya al',
        'Vazgeç',
        () async {
          await run(_users.suspend);
          return true;
        },
      );
      if (!mounted) return;
    }

    if (changed case UserSummary(:final fullName, :final suspended)) {
      AppStrip.info(context, '$fullName ${suspended ? 'askıya alındı' : 'yeniden açıldı'}.');
    } else if (failed) {
      _users.refresh();
    }
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _users.refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          const MainHeader('Kullanıcılar'),
          _search(),
          Expanded(
            child: StateBuilder(
              _users,
              const _Skeleton(),
              // Arama değişince bu ekran yeniden çizilmez; boş yazı listeyi kendisi dinler.
              ListenableBuilder(listenable: _users, builder: (_, _) => _empty()),
              (_, _) => PagedList(
                _users,
                (user, _) => UserCard(user, onTap: () => _open(user)),
                top: _gap,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _search() => ContentWidth(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: ListenableBuilder(
        listenable: _users,
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            SearchField(_query, 'Ad veya e-posta'),
            if (_users.state case DataState(:final data) when _users.search.isNotEmpty)
              NoteText('${Formats.count(data.totalItems)} kullanıcı bulundu'),
          ],
        ),
      ),
    ),
  );

  Widget _empty() => _users.search.isEmpty
      ? const StatusView(
          LucideIcons.users,
          'Henüz kullanıcı yok',
          'Kayıt olan kişiler burada görünür.',
        )
      : const StatusView(
          LucideIcons.searchX,
          'Kullanıcı bulunamadı',
          'Adı veya e-postayı kontrol edip yeniden ara.',
        );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, _UsersScreenState._gap, 18, 0),
    child: Column(
      spacing: _UsersScreenState._gap,
      children: [
        SkeletonCard(SkeletonCardKind.user),
        SkeletonCard(SkeletonCardKind.user),
        SkeletonCard(SkeletonCardKind.user),
        SkeletonCard(SkeletonCardKind.user),
      ],
    ),
  );
}
