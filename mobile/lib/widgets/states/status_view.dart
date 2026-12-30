import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../buttons/primary_button.dart';
import '../layout/content_width.dart';
import '../text/centered_line.dart';
import '../text/text_link.dart';
import 'small_spinner.dart';

/// Kalan yerin ortasında simge, başlık ve açıklama: hata, boş ve sonuç durumları.
class StatusView extends StatelessWidget {
  const StatusView(IconData this.icon, this.title, this.text, {super.key, this.button, this.link});

  /// Simgenin yerinde yükleniyor işareti döner.
  const StatusView.waiting(this.title, this.text, {super.key})
    : icon = null,
      button = null,
      link = null;

  final IconData? icon;
  final String title;
  final String text;
  final PrimaryButton? button;

  /// Düğmenin altındaki ortalı bağlantı.
  final TextLink? link;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: colors.infoBox, shape: BoxShape.circle),
                  child: Center(
                    child: icon == null
                        ? const SmallSpinner()
                        : Icon(icon, size: 34, color: colors.link),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 7),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.textMuted),
                ),
                if (button != null) ...[const SizedBox(height: 12), button!],
                if (link != null) ...[const SizedBox(height: 12), CenteredLine(link: link)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
