import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../sheets/confirm_sheet.dart';

/// Kaydedilmemiş değişiklik varken ekrandan çıkmadan önce onay ister.
class EditGuard extends ChangeNotifier {
  EditGuard(this.text);

  /// Onay penceresinin açıklaması; sekmeli ekranda sekmeyle değişir.
  String text;
  bool _dirty = false;
  bool _busy = false;

  /// Formun son hâli. `build` sırasında çağrılmaz.
  void report({required bool dirty, required bool busy}) {
    assert(
      SchedulerBinding.instance.schedulerPhase != SchedulerPhase.persistentCallbacks,
      'EditGuard.report, build sırasında çağrılamaz.',
    );
    if (dirty == _dirty && busy == _busy) return;
    _dirty = dirty;
    _busy = busy;
    notifyListeners();
  }

  /// İstek sürerken çıkılmaz; değişiklik varsa kişiye sorulur.
  Future<bool> canLeave(BuildContext context) async {
    if (_busy) return false;
    if (!_dirty) return true;
    return showConfirmSheet(
      context,
      'Kaydetmeden çıkılsın mı?',
      text,
      'Kaydetmeden çık',
      'Düzenlemeye devam et',
      () async => true,
    );
  }
}

/// [guard]'ı telefonun geri tuşuna ve iç başlığın geri simgesine bağlar.
class EditGuardScope extends StatelessWidget {
  const EditGuardScope(this.guard, {super.key, required this.child});

  final EditGuard guard;
  final Widget child;

  Future<void> _leave(BuildContext context) async {
    if (await guard.canLeave(context) && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: guard,
    builder: (context, _) => PopScope(
      canPop: !guard._dirty && !guard._busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: child,
    ),
  );
}
