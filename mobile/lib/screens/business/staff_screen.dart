import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/turkish_text.dart';
import '../../core/view_state.dart';
import '../../models/staff.dart';
import '../../providers/staff_provider.dart';
import '../../repositories/staff_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/bars/bottom_bar.dart';
import '../../widgets/buttons/icon_tap.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/cards/invitation_card.dart';
import '../../widgets/cards/invitation_tags.dart';
import '../../widgets/cards/person_row.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/layout/lined_column.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/sheets/confirm_sheet.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/inner_header.dart';
import '../../widgets/text/note_text.dart';
import '../../widgets/text/section_title.dart';
import 'invite_sheet.dart';
import 'recipient_sheet.dart';

/// Ekran 20: Çalışanlar (FR-13, FR-14).
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  static const _changedText = 'Davetin durumu değişti.';

  late final StaffProvider _staff;

  @override
  void initState() {
    super.initState();
    _staff = StaffProvider(StaffRepository(context.read<ApiClient>()))..load();
  }

  @override
  void dispose() {
    _staff.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final unsentCount = await showInviteSheet(context, _staff);
    if (mounted && unsentCount > 0) {
      AppStrip.info(context, '$unsentCount kişiye kod gönderilemedi.');
    }
  }

  Future<void> _openRecipient(StaffInvitation invitation, InvitationRecipient recipient) async {
    final result = await showRecipientSheet(
      context,
      recipient,
      _until(invitation),
      () => _staff.resend(recipient.id),
    );
    if (result == null || !mounted) return;
    if (result.resent case final resent?) return _showResent(recipient, resent);
    await _confirm(
      '${TurkishText.possessive(recipient.fullName)} daveti iptal edilsin mi?',
      'Kodu geçersiz olur. Diğer kişilerin daveti sürer, aradığın çalışan sayısı değişmez.',
      'Daveti iptal et',
      () => _staff.cancel(recipient.id),
    );
  }

  /// Şeritteki "Yeniden dene" kodu penceresiz gönderir.
  Future<void> _resendAgain(InvitationRecipient recipient) async {
    if (!mounted) return;
    final result = await _staff.resend(recipient.id);
    if (mounted) _showResent(recipient, result);
  }

  void _showResent(InvitationRecipient recipient, ResendResult result) {
    if (result.error case final error?) {
      AppStrip.error(
        context,
        error,
        text: error.hasCode('EMAIL_NOT_SENT') ? 'Kod gönderilemedi.' : null,
        onRetry: () => _resendAgain(recipient),
      );
      // Eski kod geçersiz oldu; kişi artık "Kod gitmedi" durumunda olabilir.
      _staff.refresh();
    } else {
      AppStrip.info(context, result.changed ? _changedText : 'Yeni kod gönderildi.');
    }
  }

  Future<void> _remove(Employee employee) => _confirm(
    '${employee.fullName} çıkarılsın mı?',
    'İşletmene erişimi hemen kesilir. Yaptığı işlemlerin kayıtları kalır. Yerine birini almak '
        'için yeni davet açmalısın.',
    'Çıkar',
    () async {
      await _staff.removeEmployee(employee.id);
      return false;
    },
  );

  /// Onay ister. [onConfirm], davetin durumu bu sırada değiştiyse `true` döndürür. İstek
  /// hata alıp pencere işlem yapılmadan kapandıysa liste yenilenir; işlem gerçekleşmiş
  /// olabilir.
  Future<void> _confirm(
    String title,
    String text,
    String confirmLabel,
    Future<bool> Function() onConfirm,
  ) async {
    var changed = false;
    var failed = false;
    final done = await showConfirmSheet(context, title, text, confirmLabel, 'Vazgeç', () async {
      try {
        changed = await onConfirm();
        return true;
      } on AppError {
        failed = true;
        rethrow;
      }
    });
    if (!mounted) return;
    if (changed) AppStrip.info(context, _changedText);
    if (failed && !done) _staff.refresh();
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _staff.refresh,
    child: ListenableBuilder(
      listenable: _staff,
      builder: (context, _) => Scaffold(
        backgroundColor: context.colors.listBackground,
        body: Column(
          children: [
            const InnerHeader('Çalışanlar'),
            Expanded(
              child: StateBuilder(
                _staff,
                const _Skeleton(),
                const StatusView(
                  LucideIcons.users,
                  'Henüz çalışanın yok',
                  'Davet ettiğin kişiler kabul edince takvimi seninle birlikte yönetir.',
                ),
                (_, staff) => FormBody(_parts(staff)),
              ),
            ),
          ],
        ),
        bottomNavigationBar: switch (_staff.state) {
          DataState() || EmptyState() => BottomBar(PrimaryButton('Çalışan davet et', _invite)),
          LoadingState() || ErrorState() => null,
        },
      ),
    ),
  );

  List<Widget> _parts(Staff staff) => [
    if (staff.employees.isEmpty) ...[
      const SectionTitle('Çalışanlar'),
      const NoteText('Henüz kabul eden yok.'),
    ] else ...[
      SectionTitle('Çalışanlar (${staff.employees.length})'),
      AppCard(
        padding: EdgeInsets.zero,
        LinedColumn([for (final employee in staff.employees) _employee(employee)]),
      ),
    ],
    if (staff.invitations.isNotEmpty) const SectionTitle('Davetler'),
    for (final invitation in staff.invitations) _invitation(invitation),
  ];

  Widget _employee(Employee employee) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 11),
    child: PersonRow(
      employee.fullName,
      description: employee.email,
      third: NoteText(
        Formats.dateSince(Formats.turkey(employee.startedAt), today: Formats.today()),
      ),
      trailing: IconTap(
        LucideIcons.userMinus,
        '${employee.fullName} çıkar',
        () => _remove(employee),
        size: 20,
        area: 40,
        color: context.colors.danger,
      ),
    ),
  );

  Widget _invitation(StaffInvitation invitation) => InvitationCard(
    '${invitation.wantedCount} çalışan aranıyor',
    [
      if (invitation.acceptedCount == 0)
        'Kimse kabul etmedi'
      else
        '${invitation.acceptedCount} kişi kabul etti',
      ?_endOf(invitation),
    ].join(' · '),
    invitationTag(invitation.status),
    [
      for (final recipient in invitation.recipients)
        (
          name: recipient.fullName,
          email: recipient.email,
          tag: recipientTag(recipient.status),
          onTap: recipient.status.pending ? () => _openRecipient(invitation, recipient) : null,
        ),
    ],
  );

  /// Dolan davette bitiş yazmaz.
  static String? _endOf(StaffInvitation invitation) => switch (invitation.status) {
    InvitationStatus.open => _until(invitation),
    InvitationStatus.expired =>
      '${Formats.dateAt(Formats.turkey(invitation.expiresAt), today: Formats.today())} bitti',
    InvitationStatus.full => null,
  };

  static String _until(StaffInvitation invitation) =>
      Formats.dateUntil(Formats.turkey(invitation.expiresAt), today: Formats.today());
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 16, 18, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: PartSpacing.defaultGap,
      children: [
        SkeletonBox(double.infinity, 64, 14),
        SkeletonBox(double.infinity, 64, 14),
        SkeletonBox(110, 22, 6),
        SkeletonBox(double.infinity, 230, 14),
      ],
    ),
  );
}
