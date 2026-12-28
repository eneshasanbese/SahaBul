import 'package:flutter/material.dart';

import '../services/secure_store.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._store);

  final SecureStore _store;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// Saklanan seçimi okur; ilk çizimden önce çağrılır.
  Future<void> load() async {
    final saved = await _store.readTheme();
    _mode = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
    notifyListeners();
  }

  Future<void> select(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    await _store.writeTheme(mode.name);
  }
}
