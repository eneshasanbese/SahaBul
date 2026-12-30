/// Sahanın türünün ve kaça kaç oynandığının ekrandaki yazılışı.
abstract final class PitchText {
  /// Takımdaki kişi sayısı → "7'ye 7" yazısındaki ek.
  static const _suffixes = {5: 'e', 6: 'ya', 7: 'ye', 8: 'e', 9: 'a', 10: 'a', 11: 'e'};

  /// Seçilebilen kişi sayıları.
  static final playerCounts = List<int>.unmodifiable(_suffixes.keys);

  static String type({required bool covered}) => covered ? 'Kapalı saha' : 'Açık saha';

  /// "7'ye 7".
  static String players(int perSide) => "$perSide'${_suffixes[perSide]} $perSide";
}
