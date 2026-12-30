import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/errors/app_error.dart';
import '../models/pitch_detail.dart';
import '../models/pitch_summary.dart';
import '../services/api_client.dart';

/// İşletmenin sahaları (`/api/business/pitches`).
class PitchRepository {
  const PitchRepository(this._api);

  static const _path = '/api/business/pitches';

  final ApiClient _api;

  Future<List<PitchSummary>> list() async => switch (await _api.get(_path)) {
    final List<dynamic> pitches => [for (final pitch in pitches) PitchSummary.fromJson(pitch)],
    _ => throw const ServerError(),
  };

  Future<PitchDetail> detail(int id) async => PitchDetail.fromJson(await _api.get('$_path/$id'));

  Future<PitchDetail> add(PitchInfo info) async =>
      PitchDetail.fromJson(await _api.post(_path, body: _fields(info)));

  Future<PitchDetail> update(int id, PitchInfo info) async =>
      PitchDetail.fromJson(await _api.put('$_path/$id', body: _fields(info)));

  Future<PitchDetail> publish(int id) async =>
      PitchDetail.fromJson(await _api.post('$_path/$id/publish'));

  Future<PitchDetail> unpublish(int id) async =>
      PitchDetail.fromJson(await _api.post('$_path/$id/unpublish'));

  /// Fotoğraf işlemleri, sahanın bütün fotoğraflarını yeni sırasıyla döndürür.
  Future<List<int>> addPhoto(int id, Uint8List jpeg) async => PitchDetail.readPhotoIds(
    await _api.post(
      '$_path/$id/photos',
      // Gönderilmiş `FormData` yeniden kullanılamaz; her denemede yenisi oluşur.
      body: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          jpeg,
          filename: 'photo.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        ),
      }),
    ),
  );

  Future<List<int>> deletePhoto(int id, int photoId) async =>
      PitchDetail.readPhotoIds(await _api.delete('$_path/$id/photos/$photoId'));

  Future<List<int>> makeCover(int id, int photoId) async =>
      PitchDetail.readPhotoIds(await _api.post('$_path/$id/photos/$photoId/cover'));

  Map<String, Object?> _fields(PitchInfo info) => {
    'name': info.name,
    'description': info.description.isEmpty ? null : info.description,
    'covered': info.covered,
    'playersPerSide': info.playersPerSide,
    'hasShower': info.hasShower,
    'hasParking': info.hasParking,
  };
}
