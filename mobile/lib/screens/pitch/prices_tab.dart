import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/form_provider.dart';
import '../../core/formats.dart';
import '../../core/price_input.dart';
import '../../models/pitch_detail.dart';
import '../../providers/pitch_provider.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/price_field.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/sheets/hour_sheet.dart';
import '../../widgets/text/section_title.dart';
import '../form_sender.dart';

/// Saha düzenle'nin Fiyatlar sekmesi; yalnız sahip görür (FR-17).
class PricesTab extends StatefulWidget {
  const PricesTab(this.provider, this.pitch, this.guard, {super.key});

  final PitchProvider provider;
  final PitchDetail pitch;
  final EditGuard guard;

  @override
  State<PricesTab> createState() => _PricesTabState();
}

class _PricesTabState extends State<PricesTab> with FormSender {
  static const _dayMissing = 'Gündüz fiyatını yaz.';
  static const _eveningMissing = 'Akşam fiyatını yaz.';
  static const _zero = "Fiyat 0'dan büyük olmalı.";

  final _form = FormProvider();
  final _anchors = FormAnchors([
    'weekdayDay',
    'weekdayEvening',
    'weekendDay',
    'weekendEvening',
    'eveningStartHour',
  ]);
  final _button = GlobalKey();

  final _weekdayDay = TextEditingController();
  final _weekdayEvening = TextEditingController();
  final _weekendDay = TextEditingController();
  final _weekendEvening = TextEditingController();
  int? _eveningStartHour;

  @override
  void initState() {
    super.initState();
    _fill(widget.pitch.prices);
    for (final listenable in [_weekdayDay, _weekdayEvening, _weekendDay, _weekendEvening, _form]) {
      listenable.addListener(_reportToGuard);
    }
  }

  @override
  void didUpdateWidget(PricesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, saved) = (oldWidget.pitch.prices, widget.pitch.prices);
    if (saved == old) return;
    // Yazılanlar yenilemeyle silinmez.
    if (!_differsFrom(old)) _fill(saved);
    _reportToGuard();
  }

  @override
  void dispose() {
    for (final notifier in [_weekdayDay, _weekdayEvening, _weekendDay, _weekendEvening, _form]) {
      notifier.dispose();
    }
    super.dispose();
  }

  void _fill(PitchPrices? prices) {
    String text(num? price) => price == null ? '' : PriceInput.text(price);
    _weekdayDay.text = text(prices?.weekdayDay);
    _weekdayEvening.text = text(prices?.weekdayEvening);
    _weekendDay.text = text(prices?.weekendDay);
    _weekendEvening.text = text(prices?.weekendEvening);
    _eveningStartHour = prices?.eveningStartHour;
  }

  /// Yazılar değil tutarlar karşılaştırılır: "1.500,00" ile 1500 aynıdır.
  bool _differsFrom(PitchPrices? saved) {
    bool differs(TextEditingController field, num? price) => switch (PriceInput.parse(field.text)) {
      (amount: final amount?, problem: _) => amount != price,
      (amount: _, problem: PriceProblem.empty) => price != null,
      _ => true,
    };
    return _eveningStartHour != saved?.eveningStartHour ||
        differs(_weekdayDay, saved?.weekdayDay) ||
        differs(_weekdayEvening, saved?.weekdayEvening) ||
        differs(_weekendDay, saved?.weekendDay) ||
        differs(_weekendEvening, saved?.weekendEvening);
  }

  /// Kayıtlı fiyat `build` sırasında da değişir; o sırada haber verilemez.
  void _reportToGuard() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.guard.report(dirty: _differsFrom(widget.pitch.prices), busy: _form.busy);
  });

  Future<void> _selectEvening() async {
    final hour = await showHourSheet(context, 'Saat seç', selected: _eveningStartHour);
    if (hour == null || !mounted) return;
    _form.errors.clear('eveningStartHour');
    setState(() => _eveningStartHour = hour);
    _reportToGuard();
  }

  Future<void> _submit() => send(_form, () async {
    final done = await _form.send(_check(), () => widget.provider.updatePrices(_prices()));
    if (!mounted) return done;
    if (done) {
      AppStrip.info(context, 'Değişiklikler kaydedildi.', above: _button);
    } else {
      _anchors.showFirst(_form.errors);
    }
    return done;
  });

  Map<String, String?> _check() {
    String? check(TextEditingController field, String missing) =>
        switch (PriceInput.parse(field.text).problem) {
          PriceProblem.empty => missing,
          PriceProblem.zero => _zero,
          PriceProblem.invalid => 'Geçerli bir fiyat yaz.',
          null => null,
        };
    return {
      'weekdayDay': check(_weekdayDay, _dayMissing),
      'weekdayEvening': check(_weekdayEvening, _eveningMissing),
      'weekendDay': check(_weekendDay, _dayMissing),
      'weekendEvening': check(_weekendEvening, _eveningMissing),
      'eveningStartHour': _eveningStartHour == null ? 'Bir saat seç.' : null,
    };
  }

  /// [_check]'ten geçmiş formun değerleri.
  PitchPrices _prices() {
    num amount(TextEditingController field) => PriceInput.parse(field.text).amount!;
    return PitchPrices(
      weekdayDay: amount(_weekdayDay),
      weekdayEvening: amount(_weekdayEvening),
      weekendDay: amount(_weekendDay),
      weekendEvening: amount(_weekendEvening),
      eveningStartHour: _eveningStartHour!,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) =>
        FormBody(bottomKey: _button, bottom: PrimaryButton('Kaydet', _submit, busy: _form.busy), [
          if (widget.pitch.pricesMissing)
            const InfoBox(
              '**Fiyatlar tamamlanmadan** saha oyunculara görünmez.',
              icon: LucideIcons.triangleAlert,
            ),
          const SectionTitle('Hafta içi'),
          _pair(('weekdayDay', _weekdayDay), ('weekdayEvening', _weekdayEvening)),
          const SectionTitle('Hafta sonu'),
          _pair(
            ('weekendDay', _weekendDay),
            ('weekendEvening', _weekendEvening),
            helper: 'Cumartesi ve pazar.',
          ),
          SelectField(
            key: _anchors.key('eveningStartHour'),
            'Akşam fiyatı ne zaman başlasın?',
            _eveningStartHour == null ? null : Formats.hour(_eveningStartHour!),
            _selectEvening,
            helper: 'Gece yarısından sonraki saat, başladığı günün akşam fiyatıyla satılır.',
            error: _form.errors.of('eveningStartHour'),
          ),
          const InfoBox(
            'Yeni fiyat, yapılmış rezervasyonları ve ödemesi süren saatleri değiştirmez.',
          ),
        ]),
  );

  /// Gündüz ve akşam alanı. Hata yazısı ortaktır; sayfa iki alanın hatasında da çiftin
  /// tamamına kayar.
  Widget _pair(
    (String, TextEditingController) day,
    (String, TextEditingController) evening, {
    String? helper,
  }) {
    final errors = _form.errors;
    Widget field(String label, (String, TextEditingController) price) => PriceField(
      label,
      price.$2,
      error: errors.of(price.$1) == null ? null : '',
      onChanged: (_) => errors.clear(price.$1),
    );
    return KeyedSubtree(
      key: _anchors.key(day.$1),
      child: FieldPair(
        key: _anchors.key(evening.$1),
        field('Gündüz', day),
        field('Akşam', evening),
        helper: helper,
        error: _pairError(errors.of(day.$1), errors.of(evening.$1)),
      ),
    );
  }

  /// İki alanın hatası farklıysa önce boş, sonra 0 yazılan alanın yazısı görünür.
  static String? _pairError(String? day, String? evening) {
    if (day == _dayMissing && evening == _eveningMissing) return 'Gündüz ve akşam fiyatını yaz.';
    final errors = [?day, ?evening];
    return [_dayMissing, _eveningMissing, _zero].where(errors.contains).firstOrNull ??
        errors.firstOrNull;
  }
}
