import 'package:flutter/widgets.dart';

import '../text/note_text.dart';
import 'filter_button.dart';

/// Ad araması olmayan listede sonuç sayısı ve filtre düğmesi.
class FilterRow extends StatelessWidget {
  const FilterRow(this.note, this.onFilter, this.filterCount, {super.key});

  final String note;
  final VoidCallback onFilter;
  final int filterCount;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(child: NoteText(note)),
      FilterButton(onFilter, filterCount),
    ],
  );
}
