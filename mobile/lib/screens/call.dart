import 'package:flutter/widgets.dart';

import '../core/phone_link.dart';
import '../widgets/bars/app_strip.dart';

/// Numarayı arama uygulamasında açar, açılamazsa şerit çıkarır.
Future<void> call(BuildContext context, String phone) async {
  final opened = await PhoneLink.open(phone);
  if (!opened && context.mounted) AppStrip.info(context, 'Arama uygulaması açılamadı.');
}
