import '../core/action_state.dart';
import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../core/view_state.dart';
import '../models/ad.dart';
import '../models/ad_detail.dart';
import '../models/complaint.dart';
import '../repositories/ad_repository.dart';
import '../repositories/complaint_repository.dart';
import '../repositories/join_request_repository.dart';

/// Tek ilan, istek gönderilecek satır ve ilandaki bütün işlemler (FR-51, FR-52, FR-62).
class AdDetailProvider extends LoadProvider<AdDetail> {
  AdDetailProvider(this._ads, this._requests, this._complaints, this._adId) {
    _sending.addListener(notifyListeners);
    _answering.addListener(notifyListeners);
  }

  static const _requestChanged = 'JOIN_REQUEST_CHANGED';
  static const _positionFull = 'POSITION_FULL';

  final AdRepository _ads;
  final JoinRequestRepository _requests;
  final ComplaintRepository _complaints;
  final int _adId;
  final _sending = ActionState();
  final _answering = ActionState();
  int? _selectedId;
  bool _justFilled = false;

  bool get sending => _sending.busy;
  AppError? get sendError => _sending.error;

  /// Kabul veya ret sürüyor; ilan başına aynı anda tek cevap gider.
  bool get answering => _answering.busy;
  AppError? get answerError => _answering.error;

  /// Seçilen satır istek gönderilirken doldu; başka satır seçilene kadar `true`.
  bool get justFilled => _justFilled;

  /// İstek gönderilecek satır.
  AdPosition? get selected => switch (state) {
    DataState(:final data) when _selectedId != null => data.positionOf(_selectedId!),
    _ => null,
  };

  @override
  Future<AdDetail> fetch() => _ads.detail(_adId);

  /// İlan bu kişiye artık görünmüyor.
  @override
  bool replacesData(AppError error) => error.notFound;

  @override
  void changeState(ViewState<AdDetail> state) {
    if (!_canSelect(state, _selectedId)) _selectedId = null;
    super.changeState(state);
  }

  static bool _canSelect(ViewState<AdDetail> state, int? positionId) => switch (state) {
    DataState(:final data) =>
      data.myRequest == null &&
          data.positions.any((position) => position.id == positionId && !position.full),
    _ => false,
  };

  /// Satırı seçer; seçili satırın seçimini kaldırır.
  void select(int positionId) {
    if (sending || !_canSelect(state, positionId)) return;
    _selectedId = positionId == _selectedId ? null : positionId;
    _justFilled = false;
    notifyListeners();
  }

  /// Seçilen satıra istek gönderir. Gösterilecek hata [sendError]'dadır.
  Future<void> send() => _sending.run(() async {
    final position = selected;
    if (position == null) return;
    try {
      await _change(() => _requests.send(_adId, position.id), const {'ALREADY_REQUESTED'});
    } on AppError catch (error) {
      if (error.notFound) {
        setError(error);
      } else if (error.hasCode(_positionFull)) {
        _fill(position);
      } else {
        rethrow;
      }
    }
  });

  /// Yenileme başarısız olsa da satır dolu görünür.
  void _fill(AdPosition position) {
    if (state case DataState(:final data)) {
      _justFilled = true;
      setData(data.withFilled(position.id));
      refresh();
    }
  }

  /// İsteği kabul eder. İstek artık cevap beklemiyorsa `true` döner; gösterilecek hata
  /// [answerError]'dadır.
  Future<bool> accept(int requestId) => _answer(() => _requests.accept(requestId));

  /// İsteği reddeder; sonucu [accept] gibidir.
  Future<bool> reject(int requestId) => _answer(() => _requests.reject(requestId));

  Future<bool> _answer(Future<AdDetail> Function() request) async {
    var changed = false;
    await _answering.run(() async {
      final code = await _change(request, const {_requestChanged, _positionFull});
      changed = code == _requestChanged;
    });
    return changed;
  }

  Future<void> withdraw(int requestId) => _changeByOther(() => _requests.withdraw(requestId));

  Future<void> leave(int requestId) => _changeByOther(() => _requests.leave(requestId));

  Future<void> remove(int requestId) => _changeByOther(() => _requests.remove(requestId));

  /// İlanı şikâyet eder ve bayrağını doldurur; ilan yeniden istenmez.
  Future<void> complain(ComplaintReason reason, String? description) async {
    await _complaints.send(ComplaintType.ad, _adId, reason, description);
    if (state case DataState(:final data)) setData(data.withComplaint());
  }

  Future<void> close() => _change(() => _ads.close(_adId), const {});

  /// İsteği bu sırada karşı taraf değiştirdiyse yeni durum gösterilir, hata sayılmaz.
  Future<void> _changeByOther(Future<AdDetail> Function() request) =>
      _change(request, const {_requestChanged, 'BOOKING_ALREADY_CANCELLED'});

  /// Dönen ilanı yazar. Hata [readAgain]'deyse ilanın son hâlini okuyup yazar ve kodu
  /// döndürür.
  Future<String?> _change(Future<AdDetail> Function() request, Set<String> readAgain) async {
    AdDetail ad;
    String? code;
    try {
      ad = await request();
    } on ApiError catch (error) {
      if (!readAgain.contains(error.code)) rethrow;
      code = error.code;
      ad = await fetch();
    }
    setData(ad);
    return code;
  }

  @override
  void dispose() {
    _sending.dispose();
    _answering.dispose();
    super.dispose();
  }
}
