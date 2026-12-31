import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/ad_detail.dart';
import '../../providers/ad_detail_provider.dart';
import '../../repositories/ad_repository.dart';
import '../../repositories/complaint_repository.dart';
import '../../repositories/join_request_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/bars/bottom_panel.dart';
import '../../widgets/bars/selection_bar.dart';
import '../../widgets/buttons/header_flag.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/ad_tags.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/fields/error_text.dart';
import '../../widgets/layout/form_body.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/detail_title.dart';
import '../../widgets/text/inner_header.dart';
import '../complaints/complaint_sheet.dart';
import 'joiner_section.dart';
import 'owner_section.dart';

/// Ekran 14: İlan ayrıntısı.
class AdDetailScreen extends StatefulWidget {
  const AdDetailScreen(this.adId, {super.key});

  final int adId;

  @override
  State<AdDetailScreen> createState() => _AdDetailScreenState();
}

class _AdDetailScreenState extends State<AdDetailScreen> {
  late final AdDetailProvider _ad;

  @override
  void initState() {
    super.initState();
    final api = context.read<ApiClient>();
    _ad = AdDetailProvider(
      AdRepository(api),
      JoinRequestRepository(api),
      ComplaintRepository(api),
      widget.adId,
    )..load();
  }

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await _ad.send();
    if (!mounted) return;
    if (_ad.sendError case final error?) AppStrip.error(context, error, onRetry: _send);
  }

  Future<void> _complain() async {
    final end = await showComplaintSheet(context, _ad.complain);
    if (end == ComplaintSheetEnd.untouched || end == ComplaintSheetEnd.sent) return;
    await _ad.refresh();
    if (end == ComplaintSheetEnd.contentGone && _ad.state is! ErrorState && mounted) {
      AppStrip.info(context, 'İlan kaldırıldığı için şikâyet edilemez.');
    }
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _ad.refresh,
    child: ListenableBuilder(
      listenable: _ad,
      builder: (_, _) => Scaffold(
        backgroundColor: context.colors.listBackground,
        body: Column(
          children: [
            InnerHeader('İlan', trailing: _flag()),
            Expanded(
              child: StateBuilder(
                _ad,
                const _Skeleton(),
                const SizedBox.shrink(),
                (context, ad) => FormBody(_parts(context, ad)),
                error: (error) => error.notFound ? const _AdGoneView() : null,
              ),
            ),
          ],
        ),
        bottomNavigationBar: switch (_ad.state) {
          DataState(:final data) => _selectionBar(data),
          _ => null,
        },
      ),
    ),
  );

  /// Kimin şikâyet edebileceğini backend söyler (FR-62).
  Widget? _flag() => switch (_ad.state) {
    DataState(:final data) when data.complainable || data.complained => HeaderFlag(
      complained: data.complained,
      label: 'İlanı şikâyet et',
      onTap: _complain,
    ),
    _ => null,
  };

  List<Widget> _parts(BuildContext context, AdDetail ad) {
    final title = DetailTitle(
      ad.businessName,
      '${ad.pitchName} · ${ad.districtName}, ${ad.provinceName}',
    );
    return [
      if (ad.own)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [adTag(ad.status), title],
        )
      else
        title,
      InfoCard([
        InfoItem('Tarih ve saat', _timeOf(ad)),
        if (!ad.own) InfoItem('İlanı açan', ad.ownerName),
        if (ad.note case final note?) InfoItem('Not', note, isNote: true),
      ]),
      ...ad.own ? ownerSection(context, _ad, ad) : joinerSection(context, _ad, ad),
    ];
  }

  static String _timeOf(AdDetail ad) {
    final startsAt = Formats.turkey(ad.startsAt);
    final today = DateUtils.isSameDay(startsAt, Formats.today()) ? 'Bugün, ' : '';
    return '$today${Formats.dayDate(startsAt)} · ${Formats.hourRange(startsAt.hour)}';
  }

  Widget? _selectionBar(AdDetail ad) {
    if (_ad.selected case final row?) {
      return SelectionBar(
        Text(row.label),
        Formats.feePerPerson(row.feePerPerson),
        PrimaryButton('İstek gönder', _send, busy: _ad.sending),
      );
    }
    if (!_ad.justFilled || ad.myRequest != null) return null;
    final anyOpen = ad.positions.any((row) => !row.full);
    return BottomPanel(
      child: ErrorText(
        'Bu yer az önce doldu. ${anyOpen ? 'Başka bir satır seç.' : 'Başka boş yer yok.'}',
      ),
    );
  }
}

/// Kapanmış veya kaldırılmış ilan; isteği olmayan kişi görür (FR-55).
class _AdGoneView extends StatelessWidget {
  const _AdGoneView();

  @override
  Widget build(BuildContext context) => const StatusView(
    LucideIcons.users,
    'Bu ilan artık yok',
    'İlan kaldırılmış veya kapanmış olabilir.',
  );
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
        SkeletonBox(210, 26, 6),
        SkeletonBox(160, 14, 5),
        SkeletonBox(double.infinity, 150, 14),
        SkeletonBox(140, 22, 6),
        SkeletonBox(double.infinity, 174, 14),
      ],
    ),
  );
}
