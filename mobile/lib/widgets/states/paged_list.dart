import 'package:flutter/widgets.dart';

import '../../core/paged_provider.dart';
import '../../core/view_state.dart';
import '../layout/content_width.dart';
import '../text/centered_line.dart';
import '../text/text_link.dart';
import 'small_spinner.dart';

/// Son kartı çizilince devamını isteyen liste (FR-64).
///
/// `StateBuilder`'ın içinde kullanılır; yalnız kayıt varken çizer.
class PagedList<T> extends StatelessWidget {
  const PagedList(
    this.provider,
    this.itemBuilder, {
    super.key,
    this.header,
    this.gap = 10,
    this.top = 16,
  });

  static const _side = 18.0;
  static const _bottom = 18.0;
  static const _aboveFooter = 16.0;

  final PagedProvider<T> provider;
  final Widget Function(T item, int index) itemBuilder;

  /// Kartların üstünde duran ve onlarla kayan parça.
  final Widget? header;
  final double gap;

  /// Listenin üstündeki boşluk; üstünde yerinde duran bir parça varsa [gap] kadardır.
  final double top;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) => switch (provider.state) {
      DataState(:final data) => _list(context, data),
      _ => const SizedBox.shrink(),
    },
  );

  Widget _list(BuildContext context, PagedData<T> data) {
    final itemCount = data.items.length;
    final headerCount = header == null ? 0 : 1;
    return ListView.builder(
      // load() ile gelen liste en üstten başlar; sekmeler yerlerini ayrı saklar.
      key: PageStorageKey((provider, provider.loadCount)),
      // Aramadan sonra liste kaydırılınca klavye kapanır.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: top, bottom: _bottom + MediaQuery.paddingOf(context).bottom),
      itemCount: headerCount + itemCount + (data.hasNext ? 1 : 0),
      itemBuilder: (_, position) {
        final index = position - headerCount;
        if (index < 0) return _padded(header!, above: 0);
        if (index == itemCount) return _padded(_footer(data.more), above: _aboveFooter);
        if (index == itemCount - 1) _loadMore(data);
        return _padded(itemBuilder(data.items[index], index), above: position == 0 ? 0 : gap);
      },
    );
  }

  /// Düşen devam kendiliğinden yeniden istenmez.
  void _loadMore(PagedData<T> data) {
    if (!data.hasNext || data.more != MoreStatus.idle) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.loadMore());
  }

  Widget _footer(MoreStatus more) => more == MoreStatus.failed
      ? CenteredLine(text: 'Devamı yüklenemedi.', link: TextLink('Yeniden dene', provider.loadMore))
      : const Center(child: SmallSpinner());

  Widget _padded(Widget child, {required double above}) => ContentWidth(
    child: Padding(padding: EdgeInsets.fromLTRB(_side, above, _side, 0), child: child),
  );
}
