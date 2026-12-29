/// Eklerin beklenen hâlini sayının veya sözcüğün okunuşundan bulur; koddaki
/// ek tablolarından bağımsızdır.
String spokenNumber(int number) {
  if (number == 0) return 'sıfır';
  if (number % 10 != 0) return _ones[number % 10];
  if (number % 100 != 0) return _tens[number ~/ 10 % 10];
  return number % 1000 != 0 ? 'yüz' : 'bin';
}

/// "-da": Ocak'ta, üç'te, dokuz'da.
String locativeOf(String word) => (_isVoiceless(word) ? 't' : 'd') + (_isFront(word) ? 'e' : 'a');

/// "-a": Ocak'a, iki'ye.
String dativeOf(String word) => (_endsWithVowel(word) ? 'y' : '') + (_isFront(word) ? 'e' : 'a');

/// "-ı": dört'ü, altı'sı.
String possessedOf(String word) {
  final vowel = switch (_lastVowel(word)) {
    'a' || 'ı' => 'ı',
    'o' || 'u' => 'u',
    'e' || 'i' => 'i',
    _ => 'ü',
  };
  return (_endsWithVowel(word) ? 's' : '') + vowel;
}

const _ones = ['', 'bir', 'iki', 'üç', 'dört', 'beş', 'altı', 'yedi', 'sekiz', 'dokuz'];
const _tens = ['', 'on', 'yirmi', 'otuz', 'kırk', 'elli', 'altmış', 'yetmiş', 'seksen', 'doksan'];

String _lastVowel(String word) => word.split('').lastWhere('aıoueiöü'.contains);
bool _isFront(String word) => 'eiöü'.contains(_lastVowel(word));
bool _endsWithVowel(String word) => 'aıoueiöü'.contains(word[word.length - 1]);
bool _isVoiceless(String word) => 'çfhkpsşt'.contains(word[word.length - 1]);
