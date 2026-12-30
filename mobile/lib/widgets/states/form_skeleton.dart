import 'package:flutter/widgets.dart';

import 'skeleton_box.dart';

/// Form sayfasının dört alanlık iskeleti.
class FormSkeleton extends StatelessWidget {
  const FormSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 13,
      children: [
        for (var field = 0; field < 4; field++)
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: [SkeletonBox(90, 12, 5), SkeletonBox(double.infinity, 48, 10)],
          ),
      ],
    ),
  );
}
