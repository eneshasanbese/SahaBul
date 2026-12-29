import 'package:flutter/widgets.dart';

import 'content_width.dart';
import 'part_spacing.dart';

/// Kayan sayfa: kenar boşlukları, parçalar ve altta duran düğme.
///
/// İçerik kısaysa [bottom] ekranın altındadır, uzunsa içeriğin sonunda kayar.
class FormBody extends StatelessWidget {
  const FormBody(
    this.children, {
    super.key,
    this.header,
    this.bottom,
    this.bottomKey,
    this.gap = PartSpacing.defaultGap,
  });

  static const _side = 18.0;
  static const _top = 16.0;
  static const _bottom = 18.0;

  final List<Widget> children;

  /// Kenar boşluksuz, tam genişlikte çizilir ve içerikle birlikte kayar.
  final Widget? header;
  final Widget? bottom;

  /// Bilgi şeridinin, üstünde duracağı düğmeyi bulması için.
  final Key? bottomKey;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = _bottom + MediaQuery.paddingOf(context).bottom;
    return PartSpacing(
      gap: gap,
      child: CustomScrollView(
        slivers: [
          if (header != null) SliverToBoxAdapter(child: header),
          SliverToBoxAdapter(
            child: ContentWidth(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  _side,
                  _top,
                  _side,
                  bottom == null ? bottomPadding : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: children,
                ),
              ),
            ),
          ),
          if (bottom != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ContentWidth(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(_side, gap, _side, bottomPadding),
                    child: KeyedSubtree(key: bottomKey, child: bottom!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
