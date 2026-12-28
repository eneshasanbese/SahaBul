import 'package:flutter/foundation.dart';

import 'session_provider.dart';

/// Alt menü düğmelerinin rozet sayıları; anahtarı düğmenin adresidir.
class MenuBadgeProvider extends ChangeNotifier {
  MenuBadgeProvider(this._session) {
    _session.addListener(_clearWhenSessionEnds);
  }

  final SessionProvider _session;
  final _counts = <String, int>{};

  int countOf(String path) => _counts[path] ?? 0;

  void setCount(String path, int count) {
    if (countOf(path) == count) return;
    _counts[path] = count;
    notifyListeners();
  }

  void _clearWhenSessionEnds() {
    if (_session.user != null || _counts.isEmpty) return;
    _counts.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeListener(_clearWhenSessionEnds);
    super.dispose();
  }
}
