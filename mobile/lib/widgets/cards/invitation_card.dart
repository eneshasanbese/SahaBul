import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../layout/lined_column.dart';
import 'app_card.dart';
import 'status_tag.dart';

/// Davet kartındaki kişi; [onTap] `null` ise satıra dokunulmaz, ok çizilmez.
typedef InvitationCardPerson = ({String name, String email, StatusTag tag, VoidCallback? onTap});

/// Davetin özeti ve altında davet edilen kişiler (FR-13).
class InvitationCard extends StatelessWidget {
  const InvitationCard(this.title, this.description, this.tag, this.people, {super.key});

  final String title;
  final String description;
  final StatusTag tag;
  final List<InvitationCardPerson> people;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    LinedColumn([
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    description,
                    style: TextStyle(fontSize: 13, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            tag,
          ],
        ),
      ),
      for (final person in people) _PersonLine(person),
    ]),
  );
}

class _PersonLine extends StatelessWidget {
  const _PersonLine(this.person);

  final InvitationCardPerson person;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: person.onTap != null,
      child: InkWell(
        onTap: person.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 9),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        person.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
                person.tag,
                if (person.onTap != null)
                  Icon(LucideIcons.chevronRight, size: 16, color: colors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
