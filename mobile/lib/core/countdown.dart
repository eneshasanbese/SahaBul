import 'dart:async';

import 'package:flutter/foundation.dart';

/// Her saniye haber veren geri sayım.
///
/// Bitiş zamanını tutar; uygulama arkada kalsa da kalan süre doğrudur.
class Countdown extends ChangeNotifier {
  /// Geçerli saat; testler değiştirir.
  static DateTime Function() now = DateTime.now;

  DateTime? _end;
  Timer? _timer;

  int get seconds {
    final left = _end?.difference(now()) ?? Duration.zero;
    if (left <= Duration.zero) return 0;
    return (left.inMilliseconds / Duration.millisecondsPerSecond).ceil();
  }

  /// "0:45", "4:32".
  String get label {
    final left = seconds;
    return '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
  }

  void start(int seconds) => startUntil(now().add(Duration(seconds: seconds)));

  void startUntil(DateTime end) {
    _end = end;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void _tick() {
    if (seconds == 0) _timer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
