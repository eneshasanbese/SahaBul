import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../models/pitch_page.dart';
import '../repositories/discovery_repository.dart';
import '../repositories/favorite_repository.dart';

/// Saha sayfası ve oyuncunun favorisi.
class PitchPageProvider extends LoadProvider<PitchPage> {
  PitchPageProvider(this._discovery, this._favorites, this._pitchId);

  final DiscoveryRepository _discovery;
  final FavoriteRepository _favorites;
  final int _pitchId;

  bool _favorite = false;

  /// Favori isteği bitince artar; o bitmeden istenmiş saha eski kalbi getirir.
  int _favoriteVersion = 0;
  bool _sending = false;

  bool get favorite => _favorite;

  @override
  Future<PitchPage> fetch() async {
    final version = _favoriteVersion;
    final page = await _discovery.pitch(_pitchId);
    if (version == _favoriteVersion && !_sending) _favorite = page.favorite;
    return page;
  }

  @override
  bool replacesData(AppError error) => error.notFound;

  /// Kalbi hemen değiştirir. İstekler sırayla gider, son dokunuş kazanır (FR-24).
  ///
  /// Hata olursa kalp, backend'in bildiği son hâle döner ve hata fırlatılır.
  Future<void> toggleFavorite() async {
    var saved = _favorite;
    _show(favorite: !saved);
    if (_sending) return;
    _sending = true;
    try {
      while (_favorite != saved) {
        final wanted = _favorite;
        await (wanted ? _favorites.add(_pitchId) : _favorites.remove(_pitchId));
        saved = wanted;
      }
    } on AppError {
      // O sırada yeniden dokunulup vazgeçildiyse yapılamayan iş kalmamıştır.
      if (_favorite == saved) return;
      _show(favorite: saved);
      rethrow;
    } finally {
      _sending = false;
      _favoriteVersion++;
    }
  }

  void _show({required bool favorite}) {
    _favorite = favorite;
    changeState(state);
  }
}
