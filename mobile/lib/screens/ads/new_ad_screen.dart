import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../models/ad.dart';
import '../../models/booking_detail.dart';
import '../../repositories/ad_repository.dart';
import '../../repositories/booking_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/buttons/icon_link.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/booking_card.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/fields/field_pair.dart';
import '../../widgets/fields/price_field.dart';
import '../../widgets/fields/row_form.dart';
import '../../widgets/fields/segmented_picker.dart';
import '../../widgets/fields/select_field.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/layout/form_anchors.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/section_title.dart';
import '../form_sender.dart';
import 'ad_form.dart';
import 'ad_row.dart';

/// Ekran 15: İlan aç (FR-48). [booking], açan ekrandaki rezervasyondur.
class NewAdScreen extends StatefulWidget {
  const NewAdScreen(this.booking, {super.key});

  final BookingDetail booking;

  @override
  State<NewAdScreen> createState() => _NewAdScreenState();
}

class _NewAdScreenState extends State<NewAdScreen> with FormSender {
  static const _maxNote = 500;

  late final AdForm _form;
  final _guard = EditGuard('Yazdığın bilgiler silinir.');
  final _anchors = FormAnchors([AdForm.noteField]);

  @override
  void initState() {
    super.initState();
    final api = context.read<ApiClient>();
    _form = AdForm(AdRepository(api), BookingRepository(api), widget.booking.id)
      ..addListener(_reportToGuard);
  }

  @override
  void dispose() {
    _form.dispose();
    _guard.dispose();
    super.dispose();
  }

  void _reportToGuard() => _guard.report(dirty: _form.changed, busy: _form.busy);

  Future<void> _publish() => send(_form, () async {
    final done = await _form.publish();
    if (!mounted) return done;
    if (done) {
      _finish();
    } else {
      _showFirstError();
    }
    return done;
  });

  void _finish() {
    if (_form.adId case final id?) return context.pushReplacement(AppRoutes.ad(id));
    AppStrip.info(context, _form.closedText!);
    // `pop` çıkış onayına takılmaz.
    context.pop();
  }

  void _showFirstError() {
    for (final row in _form.rows) {
      if (row.firstInvalid case final field?) return row.anchors.show(field);
    }
    _anchors.showFirst(_form.errors);
  }

  Future<void> _selectPosition(AdRow row) async {
    final selected = await showSelectSheet(
      context,
      'Mevki seç',
      () => [for (final position in PlayerPosition.values) SelectOption(position, position.label)],
      selected: row.position,
    );
    if (selected != null && mounted) row.position = selected;
  }

  @override
  Widget build(BuildContext context) => EditGuardScope(
    _guard,
    child: Scaffold(
      body: Column(
        children: [
          const InnerHeader('İlan aç'),
          Expanded(
            child: ListenableBuilder(
              listenable: _form,
              builder: (_, _) => AbsorbPointer(
                absorbing: _form.busy,
                child: FormBody(
                  _parts(),
                  bottom: PrimaryButton('İlanı yayınla', _publish, busy: _form.busy),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _parts() {
    final booking = widget.booking;
    return [
      BookingCard(
        Formats.turkey(booking.startsAt),
        booking.businessName,
        '${booking.pitchName} · ${booking.districtName}',
      ),
      const SectionTitle('Aranan oyuncular'),
      for (final (index, row) in _form.rows.indexed) _rowForm(row, index + 1),
      if (_form.canAddRow)
        Align(
          alignment: Alignment.centerLeft,
          child: IconLink(LucideIcons.plus, 'Satır ekle', _form.addRow),
        ),
      AppTextArea(
        key: _anchors.key(AdForm.noteField),
        'Not (isteğe bağlı)',
        _form.note,
        _maxNote,
        hint: 'Örn. maçtan 15 dakika önce sahada olalım.',
        error: _form.errors.of(AdForm.noteField),
        onChanged: (_) => _form.errors.clear(AdForm.noteField),
      ),
      const InfoBox(
        'İsteğini kabul ettiğin oyuncularla birbirinizin telefon numarasını görürsünüz.',
      ),
    ];
  }

  Widget _rowForm(AdRow row, int number) => RowForm('$number. satır', [
    FieldPair(
      key: row.anchors.key(AdRow.pairAnchor),
      SelectField(
        'Mevki',
        row.position?.label,
        () => _selectPosition(row),
        error: _border(row, AdRow.positionField),
      ),
      AppField(
        'Kaç kişi',
        row.count,
        hint: '1',
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
        error: _border(row, AdRow.countField),
        onChanged: (_) => row.errors.clear(AdRow.countField),
      ),
      error: row.pairError,
    ),
    SegmentedPicker(
      label: 'Seviye',
      [for (final level in PlayerLevel.values) level.label],
      row.level.index,
      (index) => row.level = PlayerLevel.values[index],
    ),
    PriceField(
      key: row.anchors.key(AdRow.feeField),
      'Kişi başı ücret',
      row.fee,
      helper: 'Yalnız bilgidir; uygulama tahsil etmez.',
      error: row.errors.of(AdRow.feeField),
      onChanged: (_) => row.errors.clear(AdRow.feeField),
    ),
  ], onRemove: _form.canRemoveRow ? () => _form.removeRow(row) : null);

  /// Hata yazısı çiftin altındadır; alanın yalnız kenarı hatalı çizilir.
  static String? _border(AdRow row, String field) => row.errors.of(field) == null ? null : '';
}

/// Rezervasyon bilgisi olmadan açılan İlan aç; Rezervasyonlarım'a döner.
class NewAdLost extends StatefulWidget {
  const NewAdLost({super.key});

  @override
  State<NewAdLost> createState() => _NewAdLostState();
}

class _NewAdLostState extends State<NewAdLost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.bookings);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
