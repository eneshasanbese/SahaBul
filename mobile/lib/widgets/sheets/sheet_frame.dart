import 'package:flutter/widgets.dart';

import '../fields/error_text.dart';
import '../layout/part_spacing.dart';
import '../text/app_link.dart';
import '../text/text_link.dart';

/// Pencerenin içeriği: yerinde kalan başlık ve düğme, arada kayan parçalar.
class SheetFrame extends StatelessWidget {
  const SheetFrame(
    this.title,
    this.children, {
    super.key,
    this.link,
    this.under,
    this.footer,
    this.fullHeight = false,
    this.busy = false,
    this.error,
    this.gap = 12,
    this.aboveSection = 9,
    this.aboveChildren,
    this.aboveFooter = 16,
  });

  static const _side = 18.0;
  static const _bottom = 22.0;
  static const _underTitle = 6.0;

  /// Başlık pencerenin en çok bu kadarını kaplar; uzunu kendi içinde kayar.
  static const _maxHeaderShare = 0.4;

  final String title;
  final List<Widget> children;

  /// Başlığın sağındaki bağlantı.
  final TextLink? link;

  /// Başlığın altındaki, kaymayan not veya etiket.
  final Widget? under;

  /// Alttaki düğme.
  final Widget? footer;

  /// Pencere, içeriği kısa olsa da en büyük yüksekliğinde açılır.
  final bool fullHeight;

  /// İstek sürerken pencere kapanmaz.
  final bool busy;

  /// Düğmenin üstündeki hata yazısı.
  final String? error;
  final double gap;

  /// Bölüm başlığının üstündeki fazladan boşluk.
  final double aboveSection;

  /// Başlık veya [under] ile parçalar arasındaki boşluk.
  final double? aboveChildren;

  /// Parçalarla düğme veya hata yazısı arasındaki boşluk.
  final double aboveFooter;

  @override
  Widget build(BuildContext context) {
    final bottom = _bottom + MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: !busy,
      child: PartSpacing(
        gap: gap,
        aboveSection: aboveSection,
        child: LayoutBuilder(
          builder: (_, constraints) => Column(
            mainAxisSize: fullHeight ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight * _maxHeaderShare),
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.fromLTRB(_side, 18, _side, 0),
                  child: _header(),
                ),
              ),
              Flexible(
                fit: fullHeight ? FlexFit.tight : FlexFit.loose,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    _side,
                    aboveChildren ?? (under == null ? _underTitle : gap),
                    _side,
                    footer == null ? bottom : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: children,
                  ),
                ),
              ),
              if (footer != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(_side, aboveFooter, _side, bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [if (error != null) ErrorText(error!), footer!],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _underTitle,
    children: [
      Row(
        spacing: 12,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
          ),
          if (link case final link?) AppLink(link.text, link.onTap),
        ],
      ),
      ?under,
    ],
  );
}
