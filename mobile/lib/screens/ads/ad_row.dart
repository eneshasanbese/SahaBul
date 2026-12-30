import 'package:flutter/widgets.dart';

import '../../core/ad_rules.dart';
import '../../core/form_errors.dart';
import '../../core/price_input.dart';
import '../../models/ad.dart';
import '../../widgets/layout/form_anchors.dart';

/// İlan formunun bir satırı. Hataları kendindedir; başka satır silinince kaymaz.
class AdRow extends ChangeNotifier {
  AdRow() {
    for (final part in [count, fee, errors]) {
      part.addListener(notifyListeners);
    }
  }

  // Alanların backend'deki adları.
  static const positionField = 'position';
  static const countField = 'neededCount';
  static const feeField = 'feePerPerson';
  static const fields = [positionField, countField, feeField];

  /// Mevki ve kişi sayısının ortak yeri; hata yazıları birdir.
  static const pairAnchor = 'pair';

  static const _firstLevel = PlayerLevel.intermediate;

  final count = TextEditingController();
  final fee = TextEditingController();
  final errors = FormErrors();
  final anchors = FormAnchors([pairAnchor, feeField]);
  PlayerPosition? _position;
  PlayerLevel _level = _firstLevel;

  PlayerPosition? get position => _position;
  PlayerLevel get level => _level;

  set position(PlayerPosition? position) {
    _position = position;
    errors.clear(positionField);
    notifyListeners();
  }

  set level(PlayerLevel level) {
    _level = level;
    notifyListeners();
  }

  /// Satır eklendiği hâlden farklı.
  bool get changed =>
      _position != null || _level != _firstLevel || count.text.isNotEmpty || fee.text.isNotEmpty;

  String? get pairError => AdRules.pair(errors.of(positionField), errors.of(countField));

  /// Hatalı ilk alanın [anchors]'taki adı; hata yoksa `null`.
  String? get firstInvalid {
    if (pairError != null) return pairAnchor;
    return errors.of(feeField) == null ? null : feeField;
  }

  /// Eski hataları siler, alanları yeniden denetler.
  void check() => errors.replaceAll({
    positionField: ?AdRules.position(_position),
    countField: ?AdRules.count(count.text),
    feeField: ?AdRules.fee(fee.text),
  });

  /// Yalnız [check] hata bulmadıysa okunur.
  NewAdPosition get value => (
    position: _position!,
    level: _level,
    neededCount: int.parse(count.text),
    // 0 yazılan ücretin tutarı `null` okunur.
    feePerPerson: PriceInput.parse(fee.text).amount ?? 0,
  );

  @override
  void dispose() {
    count.dispose();
    fee.dispose();
    errors.dispose();
    super.dispose();
  }
}
