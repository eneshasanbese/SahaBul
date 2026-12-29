import 'package:flutter/foundation.dart';

/// Formdaki alanların hata yazıları; anahtar, backend'deki alan adıdır.
class FormErrors extends ChangeNotifier {
  final _messages = <String, String>{};

  String? of(String field) => _messages[field];

  void set(String field, String message) => addAll({field: message});

  void addAll(Map<String, String> messages) {
    _messages.addAll(messages);
    notifyListeners();
  }

  /// Eski yazıların hepsini siler; form gönderilirken çağrılır.
  void replaceAll(Map<String, String> messages) {
    _messages.clear();
    addAll(messages);
  }

  /// Alanın değeri değişince çağrılır.
  void clear(String field) {
    if (_messages.remove(field) != null) notifyListeners();
  }
}
