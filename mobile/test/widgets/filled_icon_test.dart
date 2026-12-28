import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/widgets/filled_icon.dart';

void main() {
  for (final type in FilledIconType.values) {
    testWidgets('dolu ${type.name} verilen renkte ve boyutta çizilir', (tester) async {
      const color = Color(0xFFB7791F);
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(child: FilledIcon(type, size: 40, color: color)),
        ),
      );
      await tester.pumpAndSettle();

      final box = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).last);
      expect(box.size, const Size(40, 40));

      final pixels = await tester.runAsync(() => _opaqueColors(box));
      expect(pixels, {color});
    });
  }
}

/// Kenar yumuşatması dışında, çizimde kullanılan renkler.
Future<Set<Color>> _opaqueColors(RenderRepaintBoundary box) async {
  final image = await box.toImage();
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
  return {
    for (var i = 0; i < bytes.lengthInBytes; i += 4)
      if (bytes.getUint8(i + 3) == 255)
        Color.fromARGB(255, bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2)),
  };
}
