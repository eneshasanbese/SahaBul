import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/pitch_text.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/pitch_summary.dart';
import '../../models/session_user.dart';
import '../../providers/pitches_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/pitch_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/buttons/icon_link.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/pitch/business_pitch_card.dart';
import '../../widgets/pitch/owner_suspended_view.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/main_header.dart';

/// Ekran 18: Sahalar.
class PitchesScreen extends StatefulWidget {
  const PitchesScreen({super.key});

  @override
  State<PitchesScreen> createState() => _PitchesScreenState();
}

class _PitchesScreenState extends State<PitchesScreen> {
  static const _side = 18.0;
  static const _top = 16.0;
  static const _bottom = 18.0;
  static const _gap = 10.0;

  late final _api = context.read<ApiClient>();
  late final _pitches = PitchesProvider(PitchRepository(_api));
  late final _isOwner = context.read<SessionProvider>().user?.role == UserRole.owner;

  @override
  void initState() {
    super.initState();
    _pitches.load();
  }

  @override
  void dispose() {
    _pitches.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _pitches.refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          MainHeader(
            'Sahalar',
            action: _isOwner
                ? IconLink(LucideIcons.plus, 'Saha ekle', () => context.push(AppRoutes.newPitch))
                : null,
          ),
          Expanded(
            child: StateBuilder(
              _pitches,
              const _Skeleton(),
              _isOwner
                  ? const StatusView(
                      LucideIcons.landPlot,
                      'Henüz sahan yok',
                      '"Saha ekle" ile ilk sahanı ekle.',
                    )
                  : const StatusView(
                      LucideIcons.landPlot,
                      'Henüz saha yok',
                      'İşletme sahibi saha ekleyince burada görünür.',
                    ),
              (_, pitches) => _list(pitches),
              error: (error) => error.ownerSuspended ? const OwnerSuspendedView() : null,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _list(List<PitchSummary> pitches) => ListView.builder(
    padding: const EdgeInsets.only(top: _top, bottom: _bottom),
    itemCount: pitches.length,
    itemBuilder: (_, index) => ContentWidth(
      child: Padding(
        padding: EdgeInsets.fromLTRB(_side, index == 0 ? 0 : _gap, _side, 0),
        child: _card(pitches[index]),
      ),
    ),
  );

  Widget _card(PitchSummary pitch) => BusinessPitchCard(
    switch (pitch.coverPhotoId) {
      final id? => _api.photoUrl(id, thumbnail: true),
      null => null,
    },
    pitch.name,
    '${PitchText.type(covered: pitch.covered)} · ${PitchText.players(pitch.playersPerSide)}',
    averageRating: pitch.averageRating,
    reviewCount: pitch.reviewCount,
    status: pitch.status,
    onTap: () => context.push(AppRoutes.editPitch(pitch.id)),
  );
}

/// Üç kartın iskeleti.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(
      _PitchesScreenState._side,
      _PitchesScreenState._top,
      _PitchesScreenState._side,
      0,
    ),
    child: Column(
      spacing: _PitchesScreenState._gap,
      children: [
        SkeletonCard(SkeletonCardKind.pitch),
        SkeletonCard(SkeletonCardKind.pitch),
        SkeletonCard(SkeletonCardKind.pitch),
      ],
    ),
  );
}
