import '../core/debouncer.dart';
import '../core/paged_provider.dart';
import '../models/page_result.dart';
import '../models/pitch_card_data.dart';
import '../models/pitch_filter.dart';
import '../repositories/discovery_repository.dart';

/// Tüm sahalar sekmesi: arama metnine ve filtreye uyan sahalar (FR-22).
class PitchSearchProvider extends PagedProvider<PitchCardData> {
  PitchSearchProvider(this._pitches);

  final DiscoveryRepository _pitches;
  final _debouncer = Debouncer();
  String _search = '';
  PitchFilter _filter = const PitchFilter();

  PitchFilter get filter => _filter;

  /// Arama veya filtre var mı.
  bool get narrowed => _search.isNotEmpty || _filter.query.isNotEmpty;

  @override
  Future<PageResult<PitchCardData>> fetchPage(int page) => _pitches.search(_search, _filter, page);

  @override
  Object idOf(PitchCardData item) => item.id;

  /// Yazma bitince arar; aranan metin değişmediyse istek göndermez.
  void searchChanged(String text) => _debouncer.run(() {
    final search = text.trim();
    if (search == _search) return;
    _search = search;
    load();
  });

  /// [filter]'ı ve arama alanındaki [text]'i tek istekte uygular; bekleyen arama
  /// aynı metni bulunca istek göndermez.
  void apply(PitchFilter filter, String text) {
    _filter = filter;
    _search = text.trim();
    load();
  }

  @override
  void dispose() {
    _debouncer.cancel();
    super.dispose();
  }
}
