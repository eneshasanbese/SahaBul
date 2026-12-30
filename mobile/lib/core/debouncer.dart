import 'dart:async';
import 'dart:ui';

/// Yazma bitince çalışan bekleme; yeni çağrı öncekinin yerini alır (FR-75).
class Debouncer {
  static const _delay = Duration(milliseconds: 400);

  Timer? _timer;

  void run(VoidCallback action) {
    cancel();
    _timer = Timer(_delay, action);
  }

  void cancel() => _timer?.cancel();
}
