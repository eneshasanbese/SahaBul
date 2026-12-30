import '../core/load_provider.dart';
import '../models/working_hours.dart';
import '../repositories/pitch_repository.dart';
import 'pitch_provider.dart';

/// Bir sahanın çalışma saatleri; Saha düzenle'nin Çalışma saatleri sekmesi kullanır.
///
/// Sahibin askıda olduğu anlaşılırsa bunu [PitchProvider]'a da yazar (FR-70).
class WorkingHoursProvider extends LoadProvider<WorkingHours> {
  WorkingHoursProvider(this._pitches, this._pitch);

  final PitchRepository _pitches;
  final PitchProvider _pitch;

  @override
  Future<WorkingHours> fetch() => _pitch.checkingOwner(() => _pitches.workingHours(_pitch.id));

  /// [from] `null` ise değişiklik bugün başlar.
  Future<void> update(Week week, DateTime? from) async {
    setData(await _pitch.checkingOwner(() => _pitches.updateWorkingHours(_pitch.id, week, from)));
    // İlk saatler girilince sahanın durumu değişir; sekme bunu beklemez.
    _pitch.refresh();
  }
}
