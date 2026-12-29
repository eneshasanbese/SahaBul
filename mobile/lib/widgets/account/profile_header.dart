import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/turkish_text.dart';
import '../cards/role_tag.dart';

/// Hesabım'ın üstündeki baş harfler, ad ve rol.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader(this.name, this.role, {super.key});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 13,
    children: [
      Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(color: context.colors.primary, shape: BoxShape.circle),
        child: Center(
          child: ExcludeSemantics(
            child: Text(
              TurkishText.initials(name),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.colors.onPrimary,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            RoleTag(role),
          ],
        ),
      ),
    ],
  );
}
