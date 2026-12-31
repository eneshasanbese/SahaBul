import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/formats.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_notification.dart';
import '../../providers/menu_badge_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/push_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/notification_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/bars/app_strip.dart';
import '../../widgets/notification/day_header.dart';
import '../../widgets/notification/notification_card.dart';
import '../../widgets/refresh_on_return.dart';
import '../../widgets/states/paged_list.dart';
import '../../widgets/states/skeleton_box.dart';
import '../../widgets/states/skeleton_card.dart';
import '../../widgets/states/state_builder.dart';
import '../../widgets/states/status_view.dart';
import '../../widgets/text/app_link.dart';
import '../../widgets/text/main_header.dart';

/// Ekran 6: Bildirimler (FR-57).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _gap = 8.0;

  late final MenuBadgeProvider _badges;
  late final PushProvider _push;
  late final NotificationsProvider _notifications;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _badges = context.read<MenuBadgeProvider>();
    _notifications = NotificationsProvider(
      NotificationRepository(context.read<ApiClient>()),
      _badges,
    )..load();
    _lifecycle = AppLifecycleListener(onResume: _notifications.refresh);
    _push = context.read<PushProvider>()..addListener(_notifications.refresh);
  }

  @override
  void dispose() {
    _push.removeListener(_notifications.refresh);
    _lifecycle.dispose();
    _notifications.dispose();
    super.dispose();
  }

  Visitor get _visitor => Visitor.of(context.read<SessionProvider>().user);

  void _open(AppNotification notification) {
    _notifications.markRead(notification);
    final visitor = _visitor;
    final address = notification.link.addressFor(visitor);
    // Alt menünün ekranı üst üste açılmaz.
    if (address == visitor.home) {
      context.go(address);
    } else {
      context.push(address);
    }
  }

  Future<void> _markAllRead() async {
    await _notifications.markAllRead();
    if (!mounted) return;
    if (_notifications.readingAll.error case final error?) {
      AppStrip.error(context, error, onRetry: _markAllRead);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshOnReturn(
    onReturn: _notifications.refresh,
    child: Scaffold(
      backgroundColor: context.colors.listBackground,
      body: Column(
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([_notifications, _badges]),
            builder: (_, _) => MainHeader(
              'Bildirimler',
              action: _notifications.hasUnread
                  ? AppLink('Tümünü okundu say', _markAllRead, minHeight: 32)
                  : null,
            ),
          ),
          Expanded(
            child: StateBuilder(
              _notifications,
              const _Skeleton(),
              StatusView(
                LucideIcons.bell,
                'Henüz bildirimin yok',
                _visitor == Visitor.player
                    ? 'Rezervasyon ve ilanlarındaki gelişmeler burada görünür.'
                    : 'Rezervasyonlardaki gelişmeler burada görünür.',
              ),
              (_, data) => PagedList(
                _notifications,
                (notification, index) =>
                    _item(notification, index == 0 ? null : data.items[index - 1]),
                gap: _gap,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Günü [previous]'ınkinden farklı olan kartın üstünde gün başlığı durur.
  Widget _item(AppNotification notification, AppNotification? previous) {
    final day = _dayOf(notification);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        if (previous == null || _dayOf(previous) != day) DayHeader(day, first: previous == null),
        NotificationCard(notification, onTap: () => _open(notification)),
      ],
    );
  }

  String _dayOf(AppNotification notification) =>
      Formats.dayName(Formats.turkey(notification.createdAt), today: Formats.today());
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 16, 18, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _NotificationsScreenState._gap,
      children: [
        SkeletonBox(70, 14, 5),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonBox(70, 14, 5),
        SkeletonCard(SkeletonCardKind.card),
        SkeletonCard(SkeletonCardKind.card),
      ],
    ),
  );
}
