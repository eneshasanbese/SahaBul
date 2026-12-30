import 'package:flutter/widgets.dart';

import '../../core/form_errors.dart';

/// Formdaki alanların sayfadaki yeri; hatalı alana kaydırmak için kullanılır.
class FormAnchors {
  /// [fields], alanların backend'deki adlarıdır ve ekrandaki sırayla verilir.
  FormAnchors(List<String> fields) : _keys = {for (final field in fields) field: GlobalKey()};

  static const _duration = Duration(milliseconds: 200);

  final Map<String, GlobalKey> _keys;

  /// [field]'ı çizen bileşene verilir.
  GlobalKey key(String field) => _keys[field]!;

  /// Hatası olan ilk alanı gösterir.
  void showFirst(FormErrors errors) {
    final field = _keys.keys.where((field) => errors.of(field) != null).firstOrNull;
    if (field != null) show(field);
  }

  /// Hata yazısı alanı büyüttüğü için sonraki kare çizilince kaydırır.
  void show(String field) => WidgetsBinding.instance.addPostFrameCallback((_) async {
    // İlki aşağıda, ikincisi yukarıda kalan alana kaydırır; görünen yerinde kalır.
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      final context = key(field).currentContext;
      if (context == null || !context.mounted) return;
      await Scrollable.ensureVisible(context, duration: _duration, alignmentPolicy: policy);
    }
  });
}
