import '../core/errors/app_error.dart';
import '../models/pitch_detail.dart';
import '../repositories/pitch_repository.dart';

/// Saha ekleme. Saha silinemediği için aynı saha iki kez eklenmez.
class NewPitchProvider {
  /// Var olan sahaların kimliklerini hemen ister.
  NewPitchProvider(this._pitches) {
    _knownIds = _ids();
  }

  final PitchRepository _pitches;

  /// Ekran açılırken var olan sahalar; liste gelmediyse `null`.
  late final Future<Set<int>?> _knownIds;

  /// Cevabı gelmeyen eklemedeki ad; bu saha eklenmiş olabilir.
  String? _uncertainName;

  /// Sahayı ekler ve kimliğini döndürür. Önceki denemede eklendiyse yeni istek
  /// göndermez, o sahanın kimliğini döndürür.
  Future<int> add(PitchInfo info) async {
    if (await _addedBefore() case final id?) return id;
    try {
      final pitch = await _pitches.add(info);
      return pitch.id;
    } on AppError catch (error) {
      _uncertainName = error is ApiError ? null : info.name;
      rethrow;
    }
  }

  Future<int?> _addedBefore() async {
    final name = _uncertainName;
    if (name == null) return null;
    final knownIds = await _knownIds;
    if (knownIds == null) return null;
    final pitches = await _pitches.list();
    return pitches
        .where((pitch) => pitch.name == name && !knownIds.contains(pitch.id))
        .firstOrNull
        ?.id;
  }

  Future<Set<int>?> _ids() async {
    try {
      return {for (final pitch in await _pitches.list()) pitch.id};
    } on AppError {
      return null;
    }
  }
}
