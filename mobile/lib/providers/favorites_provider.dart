import '../core/errors/app_error.dart';
import '../core/paged_provider.dart';
import '../models/page_result.dart';
import '../models/pitch_card_data.dart';
import '../repositories/favorite_repository.dart';

/// Favorilerim sekmesi (FR-24).
class FavoritesProvider extends PagedProvider<PitchCardData> {
  FavoritesProvider(this._favorites);

  final FavoriteRepository _favorites;

  @override
  Future<PageResult<PitchCardData>> fetchPage(int page) => _favorites.list(page);

  @override
  Object idOf(PitchCardData item) => item.id;

  /// Kartı cevabı beklemeden kaldırır; istek düşerse kart yerine döner ve
  /// [AppError] fırlatılır.
  Future<void> removeFavorite(int id) async {
    hide(id);
    try {
      await _favorites.remove(id);
    } on AppError {
      unhide(id);
      rethrow;
    }
    unhide(id);
    // Yenilenen liste beklenmez.
    remove(id);
  }
}
