import 'package:flutter/widgets.dart';

import '../../core/action_state.dart';
import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/formats.dart';
import '../../core/view_state.dart';
import '../../models/complaint.dart';
import '../../providers/complaint_detail_provider.dart';
import '../../repositories/complaint_admin_repository.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/buttons/secondary_button_pair.dart';
import '../../widgets/cards/ad_summary_card.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/cards/complaint_tag.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/quote_box.dart';
import '../../widgets/cards/reply_tile.dart';
import '../../widgets/pitch/pitch_review_card.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';
import '../../widgets/sheets/sheet_message.dart';
import '../../widgets/states/small_spinner.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import '../../widgets/text/text_link.dart';
import 'complaint_texts.dart';

/// Şikâyet penceresi kapanınca ekranın yapacağı iş.
sealed class ComplaintAction {
  const ComplaintAction();
}

/// Şikâyet artık beklemiyor; kart kalkar. [message] şeritte yazar.
class RemoveCard extends ComplaintAction {
  const RemoveCard([this.message]);

  final String? message;
}

/// İçerik kaldırılacak; onayını ekran ister.
class AskRemoval extends ComplaintAction {
  const AskRemoval(this.complaint, {required this.rejectFailed});

  final ComplaintDetail complaint;

  /// Bundan önce ret denendi ve hata aldı.
  final bool rejectFailed;
}

/// Ret hata aldı ama yapılmış olabilir; liste yenilenir.
class RefreshList extends ComplaintAction {
  const RefreshList();
}

/// Şikâyetin ayrıntısını açar; yapılacak iş yoksa `null` döndürür.
Future<ComplaintAction?> showComplaintDetailSheet(
  BuildContext context,
  ComplaintAdminRepository complaints,
  ComplaintSummary complaint,
) => showAppSheet<ComplaintAction>(context, (_) => _ComplaintDetailSheet(complaints, complaint));

class _ComplaintDetailSheet extends StatefulWidget {
  const _ComplaintDetailSheet(this.complaints, this.complaint);

  final ComplaintAdminRepository complaints;
  final ComplaintSummary complaint;

  @override
  State<_ComplaintDetailSheet> createState() => _ComplaintDetailSheetState();
}

class _ComplaintDetailSheetState extends State<_ComplaintDetailSheet> {
  late final _detail = ComplaintDetailProvider(widget.complaints, widget.complaint.id)..load();
  final _rejecting = ActionState();

  @override
  void dispose() {
    _detail.dispose();
    _rejecting.dispose();
    super.dispose();
  }

  bool get _rejectFailed => _rejecting.error != null;

  /// Pencere düğmeye basılmadan kapatılırsa yapılacak iş.
  ComplaintAction? get _onDismiss => switch (_detail.state) {
    DataState(:final data) when data.outcome != null && widget.complaint.outcome == null =>
      const RemoveCard(),
    _ when _rejectFailed => const RefreshList(),
    _ => null,
  };

  Future<void> _reject() async {
    var message = 'Şikâyet reddedildi.';
    final done = await _rejecting.run(() async {
      try {
        await widget.complaints.reject(widget.complaint.id);
      } on ApiError catch (error) {
        if (!error.hasCode(ComplaintAdminRepository.alreadyResolved)) rethrow;
        message = ComplaintTexts.alreadyResolved;
      }
    });
    if (done && mounted) Navigator.pop(context, RemoveCard(message));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_detail, _rejecting]),
    builder: (_, _) => PopScope(
      canPop: _onDismiss == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_rejecting.busy) Navigator.pop(context, _onDismiss);
      },
      child: switch (_detail.state) {
        DataState(:final data) => _content(data),
        ErrorState(:final error) => _frame([
          SheetMessage(
            CenteredLine(text: error.shortText, link: TextLink('Yeniden dene', _detail.load)),
          ),
        ]),
        _ => _frame(const [SheetMessage(SmallSpinner())]),
      },
    ),
  );

  Widget _frame(List<Widget> children, {Widget? tag, Widget? footer}) => SheetFrame(
    ComplaintTexts.sheetTitle(widget.complaint.type),
    children,
    under: tag,
    gap: 13,
    aboveSection: 4,
    aboveChildren: 10,
    busy: _rejecting.busy,
    error: _rejecting.error?.retryText,
    footer: footer,
  );

  /// Düğmeler ve bilgi kutusu, liste ne derse desin yalnız bekleyen şikâyettedir.
  Widget _content(ComplaintDetail complaint) {
    final outcome = complaint.outcome;
    final others = outcome == null ? ComplaintTexts.othersWaiting(complaint) : null;
    return _frame(
      [
        InfoCard([
          InfoItem('Neden', complaint.reason.label),
          if (complaint.description case final description?)
            InfoItem('Açıklama', description, isNote: true),
          InfoItem('Şikâyet eden', '${complaint.reporterName}, ${_date(complaint.createdAt)}'),
          if (outcome != null) InfoItem('Sonuçlandı', _date(outcome.at)),
        ]),
        SectionTitle(ComplaintTexts.sectionTitle(complaint.type)),
        ..._reported(complaint),
        if (others != null) InfoBox(others),
      ],
      tag: outcome == null ? null : complaintTag(outcome.result),
      footer: outcome == null ? _buttons(complaint) : null,
    );
  }

  List<Widget> _reported(ComplaintDetail complaint) {
    final today = Formats.today();
    final pitch = NoteText('${complaint.businessName} · ${complaint.pitchName}');
    return switch (complaint.content) {
      ReviewContent(:final review) => [PitchReviewCard(review, today: today), pitch],
      ReplyContent(:final reply, :final review) => [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
          ReplyTile(
            ReplyData(
              reply.authorName,
              Formats.turkey(reply.createdAt),
              reply.text,
              isBusiness: reply.byBusiness,
            ),
            today: today,
          ),
        ),
        const NoteText('Şu yoruma yazıldı:'),
        QuoteBox(review.authorName, review.comment),
        pitch,
      ],
      AdContent(:final ownerName, :final note, :final ad) => [
        AdSummaryCard(ad),
        InfoCard([
          InfoItem('İlanı açan', ownerName),
          if (note != null) InfoItem('Not', note, isNote: true),
        ]),
      ],
    };
  }

  Widget _buttons(ComplaintDetail complaint) {
    final busy = _rejecting.busy;
    return SecondaryButtonPair(
      SecondaryButton('Şikâyeti reddet', busy ? null : _reject),
      SecondaryButton(
        ComplaintTexts.remove(complaint.type),
        busy
            ? null
            : () => Navigator.pop(context, AskRemoval(complaint, rejectFailed: _rejectFailed)),
      ),
    );
  }

  static String _date(DateTime time) => Formats.date(Formats.turkey(time), today: Formats.today());
}
