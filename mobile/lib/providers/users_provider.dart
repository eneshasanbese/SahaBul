import '../core/debouncer.dart';
import '../core/paged_provider.dart';
import '../core/view_state.dart';
import '../models/page_result.dart';
import '../models/user_summary.dart';
import '../repositories/user_admin_repository.dart';

/// Kullanıcı listesi, araması ve hesap işlemleri (FR-61).
class UsersProvider extends PagedProvider<UserSummary> {
  UsersProvider(this._users);

  final UserAdminRepository _users;
  final _debouncer = Debouncer();
  String _search = '';

  /// Listenin süzüldüğü metin; arama yoksa boştur.
  String get search => _search;

  @override
  Future<PageResult<UserSummary>> fetchPage(int page) => _users.list(_search, page);

  @override
  Object idOf(UserSummary item) => item.id;

  /// Yazma bitince adında veya e-postasında [text] geçenleri yükler; arama değişmediyse
  /// istek göndermez.
  void searchChanged(String text) => _debouncer.run(() {
    final search = text.trim();
    if (search == _search) return;
    _search = search;
    load();
  });

  Future<UserSummary> suspend(int id) => _apply(_users.suspend(id));

  Future<UserSummary> reactivate(int id) => _apply(_users.reactivate(id));

  Future<UserSummary> _apply(Future<UserSummary> request) async {
    final user = await request;
    if (state is DataState) {
      replace(user);
    } else {
      // Yüklenen liste işlemden önce okunmuş olabilir; yeniden istenir.
      refresh();
    }
    return user;
  }

  @override
  void dispose() {
    _debouncer.cancel();
    super.dispose();
  }
}
