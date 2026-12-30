import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/form_provider.dart';
import '../../core/pitch_text.dart';
import '../../models/pitch_detail.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/fields/segmented_picker.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/fields/switch_row.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../form_sender.dart';

/// Saha bilgilerinin formu; Bilgiler sekmesi ve yeni saha kullanır (FR-15).
class PitchForm extends StatefulWidget {
  const PitchForm({
    super.key,
    required this.saved,
    required this.guard,
    required this.above,
    required this.button,
    required this.onSave,
    required this.onSaved,
  });

  /// Backend'deki son hâli; yeni sahada formun ilk hâli.
  final PitchInfo saved;

  /// Değişikliği ve süren isteği buraya bildirir.
  final EditGuard guard;

  /// Alanların üstünde, onlarla kayan parçalar.
  final List<Widget> above;

  /// Ana düğmenin yazısı.
  final String button;
  final Future<void> Function(PitchInfo info) onSave;

  /// Başarılı kayıttan sonra ana düğmenin anahtarıyla çağrılır.
  final void Function(GlobalKey button) onSaved;

  @override
  State<PitchForm> createState() => _PitchFormState();
}

class _PitchFormState extends State<PitchForm> with FormSender {
  static const _maxName = 100;
  static const _maxDescription = 1000;

  final _form = FormProvider();
  final _anchors = FormAnchors(['name', 'description', 'playersPerSide']);
  final _button = GlobalKey();

  final _name = TextEditingController();
  final _description = TextEditingController();
  bool _covered = true;
  int? _playersPerSide;
  bool _hasShower = false;
  bool _hasParking = false;

  /// Formda duran bilgiler.
  PitchInfo get _info => PitchInfo(
    name: _name.text,
    description: _description.text,
    covered: _covered,
    playersPerSide: _playersPerSide,
    hasShower: _hasShower,
    hasParking: _hasParking,
  );

  @override
  void initState() {
    super.initState();
    _fill(widget.saved);
    for (final listenable in [_name, _description, _form]) {
      listenable.addListener(_reportToGuard);
    }
  }

  @override
  void didUpdateWidget(PitchForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.saved == oldWidget.saved) return;
    // Yazılanlar yenilemeyle silinmez.
    if (_info == oldWidget.saved) _fill(widget.saved);
    _reportToGuard();
  }

  @override
  void dispose() {
    for (final notifier in [_name, _description, _form]) {
      notifier.dispose();
    }
    super.dispose();
  }

  void _fill(PitchInfo info) {
    _name.text = info.name;
    _description.text = info.description;
    _covered = info.covered;
    _playersPerSide = info.playersPerSide;
    _hasShower = info.hasShower;
    _hasParking = info.hasParking;
  }

  /// Kayıtlı bilgi `build` sırasında da değişir; o sırada haber verilemez.
  void _reportToGuard() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.guard.report(dirty: _info != widget.saved, busy: _form.busy);
  });

  /// Yazı alanı olmayan bir değeri değiştirir.
  void _change(VoidCallback change) {
    setState(change);
    _reportToGuard();
  }

  Future<void> _selectPlayers() async {
    final selected = await showSelectSheet(
      context,
      'Kaça kaç seç',
      () => [
        for (final count in PitchText.playerCounts) SelectOption(count, PitchText.players(count)),
      ],
      selected: _playersPerSide,
    );
    if (selected == null || !mounted) return;
    _form.errors.clear('playersPerSide');
    _change(() => _playersPerSide = selected);
  }

  Future<void> _submit() => send(_form, () async {
    final done = await _form.send(_check(), () => widget.onSave(_info));
    if (!mounted) return done;
    if (done) {
      widget.onSaved(_button);
    } else {
      _anchors.showFirst(_form.errors);
    }
    return done;
  });

  Map<String, String?> _check() => {
    'name': switch (_name.text.trim().length) {
      0 => 'Saha adını yaz.',
      > _maxName => 'Saha adı en çok $_maxName karakter olabilir.',
      _ => null,
    },
    'playersPerSide': _playersPerSide == null ? 'Kaça kaç oynandığını seç.' : null,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (_, _) => FormBody(
      bottomKey: _button,
      bottom: PrimaryButton(widget.button, _submit, busy: _form.busy),
      [...widget.above, ..._fields()],
    ),
  );

  List<Widget> _fields() {
    final errors = _form.errors;
    return [
      AppField(
        key: _anchors.key('name'),
        'Saha adı',
        _name,
        hint: 'Örn. A Sahası',
        error: errors.of('name'),
        onChanged: (_) => errors.clear('name'),
      ),
      AppTextArea(
        key: _anchors.key('description'),
        'Açıklama (isteğe bağlı)',
        _description,
        _maxDescription,
        hint: 'Zemin, aydınlatma, soyunma odası…',
        error: errors.of('description'),
        onChanged: (_) => errors.clear('description'),
      ),
      SegmentedPicker(
        label: 'Saha türü',
        [PitchText.type(covered: true), PitchText.type(covered: false)],
        _covered ? 0 : 1,
        (index) => _change(() => _covered = index == 0),
      ),
      SelectField(
        key: _anchors.key('playersPerSide'),
        'Kaça kaç',
        switch (_playersPerSide) {
          final count? => PitchText.players(count),
          null => null,
        },
        _selectPlayers,
        error: errors.of('playersPerSide'),
      ),
      RowCard([
        SwitchRow(
          icon: LucideIcons.showerHead,
          'Duş var',
          _hasShower,
          (value) => _change(() => _hasShower = value),
        ),
        SwitchRow(
          icon: LucideIcons.squareParking,
          'Otopark var',
          _hasParking,
          (value) => _change(() => _hasParking = value),
        ),
      ]),
    ];
  }
}
