import 'dart:typed_data';

import '../core/action_state.dart';
import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../core/view_state.dart';
import '../models/pitch_detail.dart';
import '../repositories/pitch_repository.dart';
import '../services/photo_picker.dart';

/// Saha düzenle'nin sekmelerinin ortak verisi: bir saha ve işlemleri.
///
/// Sahibin askıda olduğu anlaşılırsa veri bırakılır, hata görünür (FR-70).
class PitchProvider extends LoadProvider<PitchDetail> {
  PitchProvider(this._pitches, this.id) {
    publishing.addListener(notifyListeners);
    photos.addListener(notifyListeners);
  }

  final PitchRepository _pitches;
  final int id;

  /// Yayına almanın durumu.
  final publishing = ActionState();

  /// Fotoğraf işlemlerinin durumu; aynı anda yalnız biri sürer.
  final photos = ActionState();
  bool _uploading = false;
  bool _refreshLater = false;

  bool get uploading => _uploading;

  PitchDetail? get _data => switch (state) {
    DataState(:final data) => data,
    _ => null,
  };

  @override
  Future<PitchDetail> fetch() => _pitches.detail(id);

  @override
  bool replacesData(AppError error) => error.ownerSuspended;

  /// Fotoğraf işlemi sürerken istenirse işlem bitince çalışır.
  @override
  Future<void> refresh() async {
    if (photos.busy) {
      _refreshLater = true;
    } else {
      await super.refresh();
    }
  }

  Future<void> update(PitchInfo info) => _write(() => _pitches.update(id, info));

  Future<void> updatePrices(PitchPrices prices) => _write(() => _pitches.updatePrices(id, prices));

  Future<bool> publish() => publishing.run(() => _write(() => _pitches.publish(id)));

  Future<void> unpublish() => _write(() => _pitches.unpublish(id));

  /// [photo], seçicinin verdiği dosyadır; açılamazsa backend'in reddettiği
  /// fotoğraf gibi `INVALID_PHOTO` hatası oluşur.
  Future<bool> addPhoto(Uint8List photo) => _changePhotos(() async {
    _uploading = true;
    try {
      return await _pitches.addPhoto(id, await PhotoPicker.prepare(photo));
    } on UnreadablePhoto {
      throw const ApiError(status: 422, code: 'INVALID_PHOTO');
    } finally {
      _uploading = false;
    }
  });

  /// Sıra hemen değişir; istek düşerse eski sıra geri gelir.
  Future<bool> makeCover(int photoId) => _changePhotos(() async {
    final old = _data?.photoIds ?? const [];
    _setPhotos([photoId, ...old.where((id) => id != photoId)]);
    try {
      return await _pitches.makeCover(id, photoId);
    } on AppError {
      _setPhotos(old);
      rethrow;
    }
  });

  Future<bool> deletePhoto(int photoId) => _changePhotos(() => _pitches.deletePhoto(id, photoId));

  /// Cevaptaki fotoğraflar yazılmaz; o sırada yüklenen fotoğraf kaybolurdu.
  Future<void> _write(Future<PitchDetail> Function() request) async {
    final pitch = await checkingOwner(request);
    setData(pitch.withPhotos(_data?.photoIds ?? pitch.photoIds));
  }

  Future<bool> _changePhotos(Future<List<int>> Function() request) async {
    if (photos.busy) return false;
    // Süren yenileme eski sırayı getirebilir; işlem bitince yeniden istenir.
    _refreshLater = refreshing;
    ignorePendingRequest();
    final done = await photos.run(() async => _setPhotos(await checkingOwner(request)));

    // Fotoğraflar başka cihazdan değişmiş.
    final outdated = switch (photos.error) {
      final error? => error.hasCode('PHOTO_LIMIT_REACHED') || error.hasCode('NOT_FOUND'),
      null => false,
    };
    if (_refreshLater || outdated) refresh();
    _refreshLater = false;
    return done;
  }

  void _setPhotos(List<int> photoIds) {
    if (_data case final pitch?) setData(pitch.withPhotos(photoIds));
  }

  /// [request] sahibin askıda olduğunu bildirirse bütün sekmelerde askı görünür.
  Future<T> checkingOwner<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AppError catch (error) {
      if (error.ownerSuspended) setError(error);
      rethrow;
    }
  }

  @override
  void dispose() {
    _refreshLater = false;
    publishing.dispose();
    photos.dispose();
    super.dispose();
  }
}
