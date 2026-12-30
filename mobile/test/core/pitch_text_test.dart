import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/pitch_text.dart';

void main() {
  test('kaça kaç yazıları', () {
    expect(PitchText.playerCounts.map(PitchText.players), [
      "5'e 5",
      "6'ya 6",
      "7'ye 7",
      "8'e 8",
      "9'a 9",
      "10'a 10",
      "11'e 11",
    ]);
  });

  test('saha türü', () {
    expect(PitchText.type(covered: true), 'Kapalı saha');
    expect(PitchText.type(covered: false), 'Açık saha');
  });
}
