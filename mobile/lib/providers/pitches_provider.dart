import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../models/pitch_summary.dart';
import '../repositories/pitch_repository.dart';

/// Sahalar: işletmenin sahaları.
class PitchesProvider extends LoadProvider<List<PitchSummary>> {
  PitchesProvider(this._pitches);

  final PitchRepository _pitches;

  @override
  Future<List<PitchSummary>> fetch() => _pitches.list();

  @override
  bool replacesData(AppError error) => error.ownerSuspended;
}
