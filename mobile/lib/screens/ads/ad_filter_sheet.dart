import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/hour_options.dart';
import '../../models/ad.dart';
import '../../models/ad_filter.dart';
import '../../models/province.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/text_link.dart';
import '../place_sheets.dart';

/// Yeni filtreyi, uygulanmadan kapatılırsa `null` döndürür (FR-50).
Future<AdFilter?> showAdFilterSheet(BuildContext context, AdFilter filter) =>
    showAppSheet<AdFilter>(context, (_) => _AdFilterSheet(filter));

class _AdFilterSheet extends StatefulWidget {
  const _AdFilterSheet(this.filter);

  final AdFilter filter;

  @override
  State<_AdFilterSheet> createState() => _AdFilterSheetState();
}

class _AdFilterSheetState extends State<_AdFilterSheet> {
  late Place? _province = widget.filter.province;
  late Place? _district = widget.filter.district;

  /// Günü geçen filtre boş açılır.
  late DateTime? _date = HourOptions.days().contains(widget.filter.date)
      ? widget.filter.date
      : null;
  late PlayerPosition? _position = widget.filter.position;
  late PlayerLevel? _level = widget.filter.level;

  Future<void> _selectProvince() async {
    final selected = await showProvinceSheet(context, _province);
    if (selected == null || selected == _province || !mounted) return;
    setState(() {
      _province = selected;
      _district = null;
    });
  }

  Future<void> _selectDistrict() async {
    final selected = await showDistrictFilterSheet(context, _province, _district);
    if (selected != null && mounted) setState(() => _district = selected.place);
  }

  Future<void> _selectDate() async {
    final selected = await showSelectSheet(
      context,
      'Tarih seç',
      () => [for (final day in HourOptions.days()) SelectOption(day, Formats.dayDate(day))],
      selected: _date,
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _selectPosition() async {
    final selected = await showSelectSheet(
      context,
      'Mevki seç',
      () => [
        // "Fark etmez" satırı olan ilan zaten her mevkiye uyar.
        for (final position in PlayerPosition.values)
          if (position != PlayerPosition.any) SelectOption(position, position.label),
      ],
      selected: _position,
    );
    if (selected != null && mounted) setState(() => _position = selected);
  }

  Future<void> _selectLevel() async {
    final selected = await showSelectSheet(
      context,
      'Seviye seç',
      () => [for (final level in PlayerLevel.values) SelectOption(level, level.label)],
      selected: _level,
    );
    if (selected != null && mounted) setState(() => _level = selected);
  }

  void _clear() => setState(() {
    _province = null;
    _district = null;
    _date = null;
    _position = null;
    _level = null;
  });

  void _submit() => Navigator.pop(
    context,
    AdFilter(
      province: _province,
      district: _district,
      date: _date,
      position: _position,
      level: _level,
    ),
  );

  @override
  Widget build(BuildContext context) => SheetFrame(
    'Filtrele',
    [
      SelectField('İl', _province?.name, _selectProvince),
      SelectField(
        'İlçe',
        _district?.name,
        _province == null ? null : _selectDistrict,
        helper: 'İsteğe bağlı',
      ),
      SelectField('Tarih', switch (_date) {
        final date? => Formats.dayDate(date),
        null => null,
      }, _selectDate),
      FieldPair(
        SelectField('Mevki', _position?.label, _selectPosition),
        SelectField('Seviye', _level?.label, _selectLevel),
      ),
    ],
    link: TextLink('Temizle', _clear),
    footer: PrimaryButton('İlanları göster', _submit),
  );
}
