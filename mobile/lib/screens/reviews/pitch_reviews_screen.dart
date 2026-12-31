import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../core/view_state.dart';
import '../../models/pitch_review.dart';
import '../../models/session_user.dart';
import '../../providers/pitch_reviews_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/complaint_repository.dart';
import '../../repositories/review_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/cards/rating_summary.dart';
import '../../widgets/pitch/owner_suspended_view.dart';
import '../../widgets/pitch/pitch_hidden_view.dart';
import '../../widgets/pitch/pitch_review_card.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/inner_header.dart';
import '../complaints/complaint_sheet.dart';
import 'reply_sheet.dart';

/// Ekran 9: Saha yorumları (FR-46, FR-62). Girişsiz kişi de okur (FR-09).
class PitchReviewsScreen extends StatefulWidget {
  const PitchReviewsScreen(this.pitchId, {super.key});

  final int pitchId;

  @override
  State<PitchReviewsScreen> createState() => _PitchReviewsScreenState();
}

class _PitchReviewsScreenState extends State<PitchReviewsScreen> {
  late final PitchReviewsProvider _reviews;
  late final UserRole? _role = context.read<SessionProvider>().user?.role;

  /// Oyuncu ve sahip her yoruma cevap yazar (FR-47).
  bool get _canReply => _role == UserRole.player || _role == UserRole.owner;

  @override
  void initState() {
    super.initState();
    final api = context.read<ApiClient>();
    _reviews = PitchReviewsProvider(ReviewRepository(api), ComplaintRepository(api), widget.pitchId)
      ..load();
  }

  @override
  void dispose() {
    _reviews.dispose();
    super.dispose();
  }

  void _reply(PitchReview review) =>
      showReplySheet(context, _reviews, review, asBusiness: _role == UserRole.owner);

  Future<void> _complain(PitchReview review, PitchReviewReply? reply) async {
    final end = await showComplaintSheet(
      context,
      (reason, description) => _reviews.complain(review.id, reply?.id, reason, description),
    );
    if (end == ComplaintSheetEnd.untouched || end == ComplaintSheetEnd.sent) return;
    await _reviews.refresh();
    if (end == ComplaintSheetEnd.contentGone && _reviews.state is! ErrorState && mounted) {
      AppStrip.info(context, 'İçerik kaldırıldığı için şikâyet edilemez.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.listBackground,
    body: Column(
      children: [
        const InnerHeader('Yorumlar'),
        Expanded(
          child: StateBuilder(
            _reviews,
            const _Skeleton(),
            const StatusView(
              LucideIcons.messageSquare,
              'Henüz yorum yok',
              'Bu sahada oynayanlar maçtan sonra puan ve yorum yazabilir.',
            ),
            (_, _) => PagedList(_reviews, (review, _) => _card(review), header: _summary()),
            error: _errorView,
          ),
        ),
      ],
    ),
  );

  Widget? _errorView(AppError error) {
    if (error.notFound) return const PitchHiddenView();
    if (error.ownerSuspended) return const OwnerSuspendedView();
    return null;
  }

  Widget? _summary() => switch (_reviews.summary) {
    final summary? when summary.averageRating != null => RatingSummary(
      summary.averageRating!,
      summary.reviewCount,
      title: '${summary.businessName} · ${summary.pitchName}',
    ),
    _ => null,
  };

  Widget _card(PitchReview review) => PitchReviewCard(
    review,
    today: Formats.today(),
    onReply: _canReply ? () => _reply(review) : null,
    onComplain: (reply) => _complain(review, reply),
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 16, 18, 0),
    child: Column(
      spacing: 10,
      children: [
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
      ],
    ),
  );
}
