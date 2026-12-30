import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/form_errors.dart';
import '../../core/formats.dart';
import '../../core/hour_options.dart';
import '../../core/price_input.dart';
import '../../models/pitch_filter.dart';
import '../../models/province.dart';
import '../../repositories/province_repository.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/price_field.dart';
import '../../widgets/fields/segmented_picker.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/text/text_link.dart';

/// Yeni filtreyi, uygulanmadan kapatılırsa `null` döndürür (FR-22).
Future<PitchFilter?> showFilterSheet(BuildContext context, PitchFilter filter) =>
    showAppSheet<PitchFilter>(context, (_) => _FilterSheet(filter));

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.filter);

  final PitchFilter filter;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  // Hata yazıları alan çiftinindir.
  static const _time = 'time';
  static const _price = 'price';
  static const _ratings = [null, 3, 4];

  final _errors = FormErrors();
  final _anchors = FormAnchors([_time, _price]);

  late Place? _province = widget.filter.province;
  late Place? _district = widget.filter.district;
  late DateTime? _date = widget.filter.date;
  late int? _hour = widget.filter.hour;
  late final _minPrice = TextEditingController(text: _priceText(widget.filter.minPrice));
  late final _maxPrice = TextEditingController(text: _priceText(widget.filter.maxPrice));
  late int? _minRating = widget.filter.minRating;

  static String _priceText(num? price) => price == null ? '' : PriceInput.text(price);

  @override
  void initState() {
    super.initState();
    _dropStarted();
  }

  @override
  void dispose() {
    _errors.dispose();
    _minPrice.dispose();
    _maxPrice.dispose();
    super.dispose();
  }

  /// Başlamış saati, günün saati kalmadıysa günü de boşaltır; boşalan alan varsa
  /// `true` döndürür.
  bool _dropStarted() {
    final date = _date;
    if (date == null) return false;
    final hours = HourOptions.hours(date);
    if (hours.isEmpty) {
      _date = null;
    } else if (_hour == null || hours.contains(_hour)) {
      return false;
    }
    _hour = null;
    return true;
  }

  Future<void> _selectProvince() async {
    final provinces = context.read<ProvinceRepository>();
    final selected = await showSelectSheet(
      context,
      'İl seç',
      () async => [
        for (final province in await provinces.all())
          SelectOption(province.place, province.place.name),
      ],
      selected: _province,
      search: 'İl ara',
      emptyText: 'Eşleşen il yok.',
    );
    if (selected == null || selected == _province || !mounted) return;
    setState(() {
      _province = selected;
      _district = null;
    });
  }

  Future<void> _selectDistrict() async {
    final provinces = context.read<ProvinceRepository>();
    // `null` ilçe "Bütün ilçeler"dir; pencerenin seçilmeden kapanmasından ayrılır.
    final selected = await showSelectSheet<({Place? place})>(
      context,
      'İlçe seç',
      () async => [
        for (final province in await provinces.all())
          if (province.place == _province)
            for (final district in province.districts)
              SelectOption((place: district), district.name),
      ],
      selected: (place: _district),
      first: const SelectOption((place: null), 'Bütün ilçeler'),
      search: 'İlçe ara',
      emptyText: 'Eşleşen ilçe yok.',
    );
    if (selected != null && mounted) setState(() => _district = selected.place);
  }

  Future<void> _selectDate() async {
    final selected = await showSelectSheet(
      context,
      'Tarih seç',
      () => [for (final day in HourOptions.days()) SelectOption(day, Formats.dayDate(day))],
      selected: _date,
    );
    if (selected == null || !mounted) return;
    _errors.clear(_time);
    setState(() {
      _date = selected;
      _dropStarted();
    });
  }

  Future<void> _selectHour() async {
    final date = _date;
    final selected = await showSelectSheet(
      context,
      'Saat seç',
      () => [
        for (final hour in date == null ? _allHours : HourOptions.hours(date))
          SelectOption(hour, Formats.hour(hour)),
      ],
      selected: _hour,
    );
    if (selected == null || !mounted) return;
    _errors.clear(_time);
    setState(() => _hour = selected);
  }

  static final _allHours = List.generate(Duration.hoursPerDay, (hour) => hour);

  void _clear() {
    _errors.replaceAll(const {});
    _minPrice.clear();
    _maxPrice.clear();
    setState(() {
      _province = null;
      _district = null;
      _date = null;
      _hour = null;
      _minRating = null;
    });
  }

  void _submit() {
    final dropped = _dropStarted();
    _errors.replaceAll({
      if (dropped || (_date == null) != (_hour == null)) _time: 'Tarih ve saati birlikte seç.',
      if (_isInvalid(_min) || _isInvalid(_max))
        _price: 'Geçerli bir fiyat yaz.'
      else if (_isReversed)
        _price: 'En çok fiyat, en az fiyattan küçük olamaz.',
    });
    if (_errors.of(_time) != null || _errors.of(_price) != null) return _anchors.showFirst(_errors);

    Navigator.pop(
      context,
      PitchFilter(
        province: _province,
        district: _district,
        date: _date,
        hour: _hour,
        minPrice: _min.amount,
        maxPrice: _max.amount,
        minRating: _minRating,
      ),
    );
  }

  ParsedPrice get _min => PriceInput.parse(_minPrice.text);
  ParsedPrice get _max => PriceInput.parse(_maxPrice.text);

  static bool _isInvalid(ParsedPrice price) => price.problem == PriceProblem.invalid;

  /// Boş ve 0 yazılan alan filtre değildir.
  bool get _isReversed => switch ((_min.amount, _max.amount)) {
    (final min?, final max?) => max < min,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _errors,
    builder: (_, _) => SheetFrame(
      'Filtrele',
      [
        SelectField('İl', _province?.name, _selectProvince),
        SelectField(
          'İlçe',
          _district?.name,
          _province == null ? null : _selectDistrict,
          helper: 'İsteğe bağlı',
        ),
        _timePair(),
        _pricePair(),
        SegmentedPicker(
          const ['Fark etmez', '3 ve üstü', '4 ve üstü'],
          _ratings.indexOf(_minRating),
          (index) => setState(() => _minRating = _ratings[index]),
          label: 'Puan',
        ),
      ],
      link: TextLink('Temizle', _clear),
      footer: PrimaryButton('Sahaları göster', _submit),
    ),
  );

  Widget _timePair() {
    final enabled = _province != null;
    final error = _errors.of(_time);
    final date = _date;
    final hour = _hour;
    return FieldPair(
      key: _anchors.key(_time),
      SelectField(
        'Tarih',
        date == null ? null : Formats.dayDate(date),
        enabled ? _selectDate : null,
        error: _border(error, when: date == null),
      ),
      SelectField(
        'Saat',
        hour == null ? null : Formats.hour(hour),
        enabled ? _selectHour : null,
        // İkisi de boşaldıysa hatalı alan yalnız tarihtir.
        error: _border(error, when: date != null && hour == null),
      ),
      helper: enabled ? null : 'Tarih ve saat için önce il seç.',
      error: error,
    );
  }

  Widget _pricePair() {
    final error = _errors.of(_price);
    void clearError(String _) => _errors.clear(_price);
    return FieldPair(
      key: _anchors.key(_price),
      PriceField(
        'En az fiyat',
        _minPrice,
        error: _border(error, when: _isInvalid(_min)),
        onChanged: clearError,
      ),
      PriceField(
        'En çok fiyat',
        _maxPrice,
        error: _border(error, when: _isInvalid(_max) || _isReversed),
        onChanged: clearError,
      ),
      error: error,
    );
  }

  /// Hata yazısı çiftin altındadır; alanın yalnız kenarı hatalı çizilir.
  static String? _border(String? error, {required bool when}) => error != null && when ? '' : null;
}
