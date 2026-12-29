import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Ekranın altından açılan pencere; içeriğini `SheetFrame` çizer.
///
/// Ekranın %85'ini ve klavyenin üstünde kalan yeri aşmaz.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  // Yoksa pencere alt menünün üstünden başlar ve menüyü karartmaz.
  useRootNavigator: true,
  isScrollControlled: true,
  enableDrag: false,
  useSafeArea: true,
  elevation: 0,
  backgroundColor: context.colors.surface,
  barrierColor: Colors.black.withValues(alpha: 0.6),
  constraints: const BoxConstraints(maxWidth: ContentWidth.max),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  clipBehavior: Clip.antiAlias,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: builder(context),
    ),
  ),
);
