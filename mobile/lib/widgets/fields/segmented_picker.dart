import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'field_label.dart';

/// Yan yana iki veya üç seçenekten biri.
class SegmentedPicker extends StatelessWidget {
  const SegmentedPicker(this.options, this.selected, this.onSelect, {super.key, this.label});

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null) FieldLabel(label!),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.colors.surfaceSecondary,
          borderRadius: BorderRadius.circular(12),
        ),
        // Bir parçanın yazısı alt satıra geçerse hepsi yükselir.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, option) in options.indexed)
                Expanded(child: _segment(context, option, index)),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _segment(BuildContext context, String option, int index) {
    final colors = context.colors;
    final isSelected = index == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        type: isSelected ? MaterialType.canvas : MaterialType.transparency,
        color: isSelected ? colors.segment : null,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: () => onSelect(index),
          borderRadius: BorderRadius.circular(9),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Center(
                heightFactor: 1,
                child: Text(
                  option,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: options.length > 2 ? 13 : 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? colors.onSegment : colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
