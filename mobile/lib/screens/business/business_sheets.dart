import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/form_errors.dart';
import '../../core/formats.dart';
import '../../core/view_state.dart';
import '../../models/business.dart';
import '../../models/business_detail.dart';
import '../../models/business_summary.dart';
import '../../providers/business_detail_provider.dart';
import '../../repositories/business_admin_repository.dart';
import '../../widgets/business/pitch_status_tag.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/buttons/secondary_button_pair.dart';
import '../../widgets/cards/app_row.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/row_card.dart';
import '../../widgets/fields/app_text_area.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/sheets/sheet_message.dart';
import '../../widgets/states/small_spinner.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import '../../widgets/text/text_link.dart';

enum BusinessAction { approve, reject, openCalendar }

/// İşletme penceresinin sonucu: basılan düğme ve listedeki kartın eskiyip eskimediği.
typedef BusinessSheetResult = ({BusinessAction? action, bool outdated});

/// İşletmenin bilgilerini açar; [listed] açıldığı sekmenin durumudur.
Future<BusinessSheetResult> showBusinessSheet(
  BuildContext context,
  BusinessAdminRepository businesses,
  BusinessSummary business,
  BusinessStatus listed,
) async {
  final result = await showAppSheet<BusinessSheetResult>(
    context,
    (_) => _BusinessSheet(businesses, business, listed),
  );
  return result ?? (action: null, outdated: false);
}

class _BusinessSheet extends StatefulWidget {
  const _BusinessSheet(this.businesses, this.business, this.listed);

  final BusinessAdminRepository businesses;
  final BusinessSummary business;
  final BusinessStatus listed;

  @override
  State<_BusinessSheet> createState() => _BusinessSheetState();
}

class _BusinessSheetState extends State<_BusinessSheet> {
  late final _detail = BusinessDetailProvider(widget.businesses, widget.business.id)..load();

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  /// Başvurunun durumu, liste yüklendikten sonra değişti.
  bool get _outdated => switch (_detail.state) {
    DataState(:final data) => data.status != widget.listed,
    _ => false,
  };

  void _close([BusinessAction? action]) =>
      Navigator.pop(context, (action: action, outdated: _outdated));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _detail,
    builder: (_, _) => PopScope(
      canPop: !_outdated,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: switch (_detail.state) {
        DataState(:final data) => _content(data),
        ErrorState(:final error) => _frame(widget.listed, [
          SheetMessage(
            CenteredLine(text: error.shortText, link: TextLink('Yeniden dene', _detail.load)),
          ),
        ]),
        _ => _frame(widget.listed, const [SheetMessage(SmallSpinner())]),
      },
    ),
  );

  Widget _content(BusinessDetail detail) {
    final day = Formats.dateAt(Formats.turkey(detail.changedAt), today: Formats.today());
    return switch (detail.status) {
      BusinessStatus.approved => _frame(
        BusinessStatus.approved,
        [
          ..._pitches(detail.pitches),
          const SectionTitle('Başvuru bilgileri'),
          _application(detail),
        ],
        note: '$day onaylandı',
        footer: PrimaryButton('Takvimi aç', () => _close(BusinessAction.openCalendar)),
      ),
      BusinessStatus.rejected => _frame(BusinessStatus.rejected, [
        InfoCard([InfoItem('Ret gerekçesi', detail.rejectionReason ?? '', isNote: true)]),
        _application(detail),
      ], note: '$day reddedildi'),
      _ => _frame(
        BusinessStatus.pending,
        [_application(detail)],
        note: '$day başvurdu',
        footer: SecondaryButtonPair(
          SecondaryButton('Reddet', () => _close(BusinessAction.reject)),
          SecondaryButton('Onayla', () => _close(BusinessAction.approve)),
        ),
      ),
    };
  }

  /// Onaylı işletme form penceresinde, diğerleri karar penceresinin düzeninde açılır.
  Widget _frame(BusinessStatus status, List<Widget> children, {String? note, Widget? footer}) {
    final under = note == null ? null : NoteText(note);
    final name = widget.business.name;
    return status == BusinessStatus.approved
        ? SheetFrame(name, children, under: under, footer: footer, fullHeight: true, gap: 13)
        : SheetFrame(
            name,
            children,
            under: under,
            footer: footer,
            gap: 13,
            aboveSection: 4,
            aboveChildren: 10,
          );
  }

  List<Widget> _pitches(List<BusinessPitch> pitches) => [
    SectionTitle(pitches.isEmpty ? 'Sahalar' : 'Sahalar (${pitches.length})'),
    if (pitches.isEmpty)
      const NoteText('Henüz saha eklenmemiş.')
    else
      RowCard([
        for (final pitch in pitches)
          AppRow(LucideIcons.landPlot, pitch.name, tag: PitchStatusTag(pitch.status)),
      ]),
  ];

  Widget _application(BusinessDetail detail) => InfoCard([
    InfoItem('Sahibi', detail.ownerName),
    InfoItem('Sahibin e-postası', detail.ownerEmail),
    InfoItem('İşletme telefonu', Formats.phone(detail.phone)),
    InfoItem('İl / ilçe', '${detail.provinceName} / ${detail.districtName}'),
    InfoItem('Açık adres', detail.address),
    InfoItem('Vergi numarası', detail.taxNumber),
  ]);
}

/// Onay ister; onaylandıysa `true` döndürür.
Future<bool> showApproveSheet(
  BuildContext context,
  String name,
  Future<void> Function() onApprove,
) => showConfirmSheet(
  context,
  '$name onaylansın mı?',
  'Sahibi saha ekleyip rezervasyon almaya başlayabilir. Onay geri alınamaz.',
  'Onayla',
  'Vazgeç',
  () async {
    await onApprove();
    return true;
  },
  danger: false,
);

/// Gerekçe ister; reddedildiyse `true` döndürür.
Future<bool> showRejectSheet(
  BuildContext context,
  String name,
  Future<void> Function(String reason) onReject,
) {
  final errors = FormErrors();
  var reason = '';
  return showConfirmSheet(
    context,
    'Başvuruyu reddet',
    name,
    'Reddet',
    'Vazgeç',
    () async {
      if (reason.isEmpty) {
        errors.set('reason', 'Gerekçeyi yaz.');
        return false;
      }
      try {
        await onReject(reason);
        return true;
      } on ApiError catch (error) {
        if (!error.fieldErrors.containsKey('reason')) rethrow;
        errors.addAll(error.fieldErrors);
        return false;
      }
    },
    extra: _ReasonField(errors, (text) {
      errors.clear('reason');
      reason = text.trim();
    }),
  );
}

/// Ret penceresinin gerekçe alanı ve açıklaması.
class _ReasonField extends StatefulWidget {
  const _ReasonField(this.errors, this.onChanged);

  final FormErrors errors;
  final ValueChanged<String> onChanged;

  @override
  State<_ReasonField> createState() => _ReasonFieldState();
}

class _ReasonFieldState extends State<_ReasonField> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      ListenableBuilder(
        listenable: widget.errors,
        builder: (_, _) => AppTextArea(
          'Gerekçe',
          _reason,
          500,
          hint: 'Neyi düzeltmesi gerekiyor?',
          error: widget.errors.of('reason'),
          onChanged: widget.onChanged,
        ),
      ),
      const InfoBox('Gerekçeyi işletme sahibi görür. Başvurusunu düzeltip yeniden gönderebilir.'),
    ],
  );
}
