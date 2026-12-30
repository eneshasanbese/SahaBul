import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_summary.dart';
import 'app_card.dart';
import 'person_row.dart';
import 'role_tag.dart';
import 'status_tag.dart';

/// Yöneticinin listesindeki kullanıcı.
class UserCard extends StatelessWidget {
  const UserCard(this.user, {super.key, required this.onTap});

  final UserSummary user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 11),
    onTap: onTap,
    PersonRow(
      user.fullName,
      description: user.email,
      third: Padding(padding: const EdgeInsets.only(top: 4), child: UserTags(user)),
      trailing: Icon(LucideIcons.chevronRight, size: 16, color: context.colors.textSecondary),
    ),
  );
}

/// Kullanıcının rolü ve tek durum etiketi (docs/05 Ekran 23). "Aktif" yalnız pencerede
/// ([inSheet]) yazar.
class UserTags extends StatelessWidget {
  const UserTags(this.user, {super.key, this.inSheet = false});

  final UserSummary user;
  final bool inSheet;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 4, children: [RoleTag(user.role.label), ?_status()]);

  StatusTag? _status() {
    if (user.suspended) return const StatusTag('Askıda', StatusTone.negative);
    return switch (user.status) {
      AccountStatus.unverified => const StatusTag('Doğrulanmamış', StatusTone.neutral),
      AccountStatus.passive => const StatusTag('Pasif', StatusTone.neutral),
      AccountStatus.active => inSheet ? const StatusTag('Aktif', StatusTone.neutral) : null,
    };
  }
}
