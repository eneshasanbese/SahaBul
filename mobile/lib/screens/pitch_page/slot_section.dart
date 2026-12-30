import 'package:flutter/widgets.dart';

import '../../core/errors/app_error_text.dart';
import '../../core/view_state.dart';
import '../../models/day_slots.dart';
import '../../providers/day_slots_provider.dart';
import '../../widgets/cards/info_box.dart';
import '../../widgets/fields/day_picker.dart';
import '../../widgets/layout/content_width.dart';
import '../../widgets/layout/part_spacing.dart';
import '../../widgets/pitch/slot_grid.dart';
import '../../widgets/states/small_spinner.dart';
import '../../widgets/text/centered_line.dart';
import '../../widgets/text/text_link.dart';

/// Gün seçici ve seçili günün saatleri; saatler gelmezse sayfanın kalanı durur.
class SlotSection extends StatefulWidget {
  const SlotSection(this.provider, {super.key, required this.side});

  final DaySlotsProvider provider;

  /// Saatlerin iki yanındaki boşluk; gün seçici ekranın kenarına uzanır.
  final double side;

  @override
  State<SlotSection> createState() => _SlotSectionState();
}

class _SlotSectionState extends State<SlotSection> {
  static const _daysAfter = 14;

  final _content = GlobalKey();

  /// Son çizilen saatlerin yüksekliği; gün değişirken sayfa yerinden oynamaz.
  double _height = 0;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_keepHeight);
  }

  @override
  void dispose() {
    widget.provider.removeListener(_keepHeight);
    super.dispose();
  }

  /// Yeni gün istenince eski günün saatleri henüz ekrandadır.
  void _keepHeight() {
    if (widget.provider.state is! LoadingState) return;
    _height = _content.currentContext?.size?.height ?? _height;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.provider,
    builder: (_, _) {
      final DaySlotsProvider(:today, :selectedDay, :selectDay) = widget.provider;
      return Column(
        spacing: PartSpacing.defaultGap,
        children: [
          DayPicker(
            [for (var i = 0; i <= _daysAfter; i++) today.add(Duration(days: i))],
            today,
            selectedDay,
            selectDay,
          ),
          ContentWidth(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.side),
              child: _slots(),
            ),
          ),
        ],
      );
    },
  );

  Widget _slots() => switch (widget.provider.state) {
    DataState(:final data) => KeyedSubtree(key: _content, child: _day(data)),
    ErrorState(:final error) => _placeholder(
      CenteredLine(text: error.shortText, link: TextLink('Yeniden dene', widget.provider.load)),
    ),
    LoadingState() || EmptyState() => _placeholder(const SmallSpinner()),
  };

  Widget _placeholder(Widget child) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: _height),
    child: Center(heightFactor: 1, child: child),
  );

  Widget _day(DaySlots day) {
    if (day.closed) return const InfoBox('Saha bu gün kapalı. Başka bir gün seç.');
    if (day.slots.isEmpty) return const InfoBox('Bugün için saat kalmadı. Başka bir gün seç.');
    return SlotGrid(day.slots, widget.provider.selected, widget.provider.toggle);
  }
}
