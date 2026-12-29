import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Açılış görünümündeki yükleniyor işareti.
class BrandSpinner extends StatelessWidget {
  const BrandSpinner({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 34,
    child: CircularProgressIndicator(
      strokeWidth: 3,
      strokeAlign: BorderSide.strokeAlignInside,
      color: context.colors.onBrand,
      backgroundColor: context.colors.brandLine,
      semanticsLabel: 'Yükleniyor',
    ),
  );
}
