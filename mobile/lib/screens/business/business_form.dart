import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/business_rules.dart';
import '../../core/form_provider.dart';
import '../../models/business.dart';
import '../../models/province.dart';
import '../../providers/business_provider.dart';
import '../../repositories/province_repository.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/status_card.dart';
import '../../widgets/cards/status_tag.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/fields/segmented_picker.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/text/body_text.dart';
import '../form_sender.dart';

/// Başvuru formu; onaylı işletmede bilgileri değiştirme formu.
class BusinessForm extends StatefulWidget {
  const BusinessForm(this.provider, this.saved, {super.key});

  final BusinessProvider provider;

  /// Backend'deki son hâli.
  final Business saved;

  @override
  State<BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends State<BusinessForm> with FormSender {
  final _form = FormProvider();
  final _anchors = FormAnchors(['name', 'phone', 'districtId', 'address', 'taxNumber']);
  final _guard = EditGuard('İşletme bilgilerinde yaptığın değişiklik silinir.');
  final _button = GlobalKey();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _taxNumber = TextEditingController();
  bool _mobilePhone = true;
  Place? _province;
  Place? _district;

  bool get _approved => widget.saved.status == BusinessStatus.approved;

  /// Formda duran bilgiler.
  BusinessInfo get _info => BusinessInfo(
    name: _name.text,
    phone: _phone.phone,
    province: _province,
    district: _district,
    address: _address.text,
    taxNumber: _taxNumber.text,
  );

  @override
  void initState() {
    super.initState();
    _fill(widget.saved.info);
    for (final listenable in [_name, _phone, _address, _form]) {
      listenable.addListener(_reportToGuard);
    }
  }

  @override
  void didUpdateWidget(BusinessForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, saved) = (oldWidget.saved.info, widget.saved.info);
    if (saved == old) return;
    if (_info == old) _fill(saved);
    _reportToGuard();
  }

  @override
  void dispose() {
    for (final notifier in [_name, _phone, _address, _taxNumber, _form, _guard]) {
      notifier.dispose();
    }
    super.dispose();
  }

  void _fill(BusinessInfo info) {
    _name.text = info.name;
    _phone.phone = info.phone;
    _mobilePhone = info.phone.isEmpty || info.phone.startsWith('+905');
    _province = info.province;
    _district = info.district;
    _address.text = info.address;
    _taxNumber.text = info.taxNumber;
  }

  /// Yalnız onaylı işletmenin formundan çıkarken sorulur.
  void _reportToGuard() {
    if (!_approved) return;
    // Kayıtlı bilgi `build` sırasında da değişir; o sırada haber verilemez.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _guard.report(dirty: _info != widget.saved.info, busy: _form.busy);
    });
  }

  void _selectPhoneType(int index) {
    _form.errors.clear('phone');
    setState(() => _mobilePhone = index == 0);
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
    _setPlace(selected, null);
  }

  Future<void> _selectDistrict() async {
    final provinces = context.read<ProvinceRepository>();
    final selected = await showSelectSheet(
      context,
      'İlçe seç',
      () async => [
        for (final province in await provinces.all())
          if (province.place == _province)
            for (final district in province.districts) SelectOption(district, district.name),
      ],
      selected: _district,
      search: 'İlçe ara',
      emptyText: 'Eşleşen ilçe yok.',
    );
    if (selected != null && mounted) _setPlace(_province, selected);
  }

  void _setPlace(Place? province, Place? district) {
    _form.errors.clear('districtId');
    setState(() {
      _province = province;
      _district = district;
    });
    _reportToGuard();
  }

  Future<void> _submit() => send(_form, () async {
    final done = await _form.send(_check(), _save);
    if (!mounted) return done;
    if (!done) {
      _anchors.showFirst(_form.errors);
    } else if (_approved) {
      AppStrip.info(context, 'Değişiklikler kaydedildi.', above: _button);
    }
    return done;
  });

  Map<String, String?> _check() => {
    'name': BusinessRules.name(_name.text),
    'phone': BusinessRules.phone(_phone.phone, mobile: _mobilePhone),
    'districtId': BusinessRules.place(_province, _district),
    'address': BusinessRules.address(_address.text),
    'taxNumber': BusinessRules.taxNumber(_taxNumber.text),
  };

  Future<void> _save() => _approved ? widget.provider.update(_info) : widget.provider.apply(_info);

  @override
  Widget build(BuildContext context) => EditGuardScope(
    _guard,
    child: ListenableBuilder(
      listenable: _form,
      builder: (_, _) => FormBody(
        bottomKey: _button,
        bottom: PrimaryButton(
          switch (widget.saved.status) {
            BusinessStatus.approved => 'Kaydet',
            BusinessStatus.rejected => 'Yeniden gönder',
            _ => 'Başvuruyu gönder',
          },
          _submit,
          busy: _form.busy,
        ),
        [?_introduction(), ..._fields()],
      ),
    ),
  );

  Widget? _introduction() => switch (widget.saved.status) {
    BusinessStatus.none => const BodyText(
      'İşletmeni tanıt. Yönetici onaylayınca saha ekleyip rezervasyon almaya başlarsın.',
    ),
    BusinessStatus.rejected => StatusCard(
      const StatusTag('Reddedildi', StatusTone.negative),
      '**Gerekçe:** ${widget.saved.rejectionReason}',
    ),
    _ => null,
  };

  List<Widget> _fields() {
    final errors = _form.errors;
    return [
      AppField(
        key: _anchors.key('name'),
        'İşletme adı',
        _name,
        hint: 'Örn. Merkez Halı Saha',
        error: errors.of('name'),
        onChanged: (_) => errors.clear('name'),
      ),
      SegmentedPicker(
        label: 'İşletme telefonu',
        const ['Cep telefonu', 'Sabit hat / 0850'],
        _mobilePhone ? 0 : 1,
        _selectPhoneType,
      ),
      PhoneField(
        key: _anchors.key('phone'),
        _phone,
        label: 'Numara',
        hint: _mobilePhone ? '5XX XXX XX XX' : '2XX XXX XX XX',
        prefix: false,
        error: errors.of('phone'),
        onChanged: (_) => errors.clear('phone'),
      ),
      _placeFields(errors.of('districtId')),
      AppTextArea(
        key: _anchors.key('address'),
        'Açık adres',
        _address,
        500,
        hint: 'Mahalle, cadde veya sokak, numara',
        error: errors.of('address'),
        onChanged: (_) => errors.clear('address'),
      ),
      AppField(
        key: _anchors.key('taxNumber'),
        'Vergi numarası',
        _taxNumber,
        hint: 'Yalnız rakam',
        helper: _approved ? 'Vergi numarası değiştirilemez.' : 'En çok 30 hane, boşluksuz.',
        keyboard: TextInputType.number,
        enabled: !_approved,
        error: errors.of('taxNumber'),
        onChanged: (_) => errors.clear('taxNumber'),
      ),
    ];
  }

  /// [error] çiftin altında yazar; yalnız eksik alanın kenarı hata rengindedir.
  Widget _placeFields(String? error) {
    final provinceMissing = _province == null;
    final border = error == null ? null : '';
    return FieldPair(
      key: _anchors.key('districtId'),
      SelectField('İl', _province?.name, _selectProvince, error: provinceMissing ? border : null),
      SelectField(
        'İlçe',
        _district?.name,
        provinceMissing ? null : _selectDistrict,
        error: provinceMissing ? null : border,
      ),
      error: error,
    );
  }
}
