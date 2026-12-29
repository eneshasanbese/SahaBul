import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../core/errors/app_error_text.dart';
import '../../core/turkish_text.dart';
import '../fields/search_field.dart';
import '../layout/lined_column.dart';
import '../states/small_spinner.dart';
import '../text/centered_line.dart';
import '../text/text_link.dart';
import 'app_sheet.dart';
import 'option_row.dart';
import 'sheet_frame.dart';

/// Seçim penceresindeki satır.
class SelectOption<T> {
  const SelectOption(this.value, this.label);

  final T value;
  final String label;
}

/// Seçilen değeri, seçilmeden kapatılırsa `null` döndürür.
///
/// [options] hazır listeyi veya backend'den gelecek listeyi verir; istek
/// `AppError` ile düşerse "Yeniden dene" onu yeniden çağırır. [first] en üstte
/// durur ve ararken görünmez. [search] arama alanının ipucudur; verilmezse arama
/// alanı yoktur. Eşleşen yoksa [emptyText] yazar.
Future<T?> showSelectSheet<T>(
  BuildContext context,
  String title,
  FutureOr<List<SelectOption<T>>> Function() options, {
  T? selected,
  SelectOption<T>? first,
  String? search,
  String? emptyText,
}) => showAppSheet<T>(
  context,
  (_) => _SelectSheet<T>(
    title: title,
    options: options,
    selected: selected,
    first: first,
    search: search,
    emptyText: emptyText,
  ),
);

class _SelectSheet<T> extends StatefulWidget {
  const _SelectSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.first,
    required this.search,
    required this.emptyText,
  });

  final String title;
  final FutureOr<List<SelectOption<T>>> Function() options;
  final T? selected;
  final SelectOption<T>? first;
  final String? search;
  final String? emptyText;

  @override
  State<_SelectSheet<T>> createState() => _SelectSheetState<T>();
}

class _SelectSheetState<T> extends State<_SelectSheet<T>> {
  final _query = TextEditingController();
  final _selectedRow = GlobalKey();

  /// Liste gelene kadar `null`.
  List<SelectOption<T>>? _options;
  AppError? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result = widget.options();
    if (result is List<SelectOption<T>>) return _show(result);
    try {
      final options = await result;
      if (mounted) setState(() => _show(options));
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _show(List<SelectOption<T>> options) {
    _options = options;
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected());
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  /// Seçili satır görünmüyorsa ortaya kaydırır.
  void _centerSelected() {
    final row = _selectedRow.currentContext;
    if (row == null) return;
    final viewport = RenderAbstractViewport.of(row.findRenderObject());
    final position = Scrollable.of(row).position;
    final atTop = viewport.getOffsetToReveal(row.findRenderObject()!, 0).offset;
    final atBottom = viewport.getOffsetToReveal(row.findRenderObject()!, 1).offset;
    final visible = position.pixels >= atBottom && position.pixels <= atTop;
    if (!visible) Scrollable.ensureVisible(row, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    widget.title,
    [ValueListenableBuilder(valueListenable: _query, builder: (_, query, _) => _rows(query.text))],
    under: widget.search == null ? null : SearchField(_query, widget.search!),
    aboveChildren: widget.search == null ? null : 4,
    fullHeight: widget.search != null,
  );

  Widget _rows(String text) {
    if (_error case final error?) {
      return _message(CenteredLine(text: error.shortText, link: TextLink('Yeniden dene', _retry)));
    }
    final options = _options;
    if (options == null) return _message(const SmallSpinner());

    final query = TurkishText.searchKey(text);
    final shown = [
      if (query.isEmpty) ?widget.first,
      ...options.where((option) => TurkishText.searchKey(option.label).contains(query)),
    ];
    if (shown.isEmpty) return _message(CenteredLine(text: widget.emptyText ?? ''));
    return LinedColumn([for (final option in shown) _row(option)]);
  }

  Widget _row(SelectOption<T> option) {
    final isSelected = option.value == widget.selected;
    return OptionRow(
      key: isSelected ? _selectedRow : null,
      option.label,
      isSelected,
      () => Navigator.pop(context, option.value),
    );
  }

  Widget _message(Widget child) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: OptionRow.height),
    child: Center(heightFactor: 1, child: child),
  );
}
