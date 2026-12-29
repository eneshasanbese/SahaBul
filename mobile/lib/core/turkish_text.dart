/// Dart'ın büyük-küçük harf çevirisi Türkçedeki I/ı ve İ/i ayrımını bilmez.
abstract final class TurkishText {
  static final _spaces = RegExp(r'\s+');
  static final _vowels = RegExp('[aıoueiöü]');

  static String lower(String text) => text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

  static String upper(String text) => text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

  /// Ad aramasında karşılaştırılan metin (FR-22); backend de aynısını üretir.
  static String searchKey(String text) => lower(text.trim());

  /// İlk ve son sözcüğün baş harfi: "Ayşe Nur İnce" → "Aİ".
  static String initials(String name) {
    final words = name.trim().split(_spaces).where((word) => word.isNotEmpty).toList();
    if (words.isEmpty) return '';
    return [_firstLetter(words.first), if (words.length > 1) _firstLetter(words.last)].join();
  }

  /// "Selin Ak'ın", "Can Su'nun".
  static String possessive(String name) {
    final letters = lower(name).replaceAll('â', 'a').replaceAll('î', 'i').replaceAll('û', 'u');
    final lastVowel = letters.lastIndexOf(_vowels);
    if (lastVowel < 0) return "$name'in";
    final suffix = switch (letters[lastVowel]) {
      'a' || 'ı' => 'ın',
      'o' || 'u' => 'un',
      'e' || 'i' => 'in',
      _ => 'ün',
    };
    final endsWithVowel = lastVowel == letters.length - 1;
    return "$name'${endsWithVowel ? 'n' : ''}$suffix";
  }

  static String _firstLetter(String word) => upper(String.fromCharCode(word.runes.first));
}
