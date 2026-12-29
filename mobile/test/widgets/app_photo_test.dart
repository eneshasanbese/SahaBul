import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sahabul/widgets/cards/app_photo.dart';

import '../support/screen.dart';

void main() {
  final workingSource = AppPhoto.source;
  tearDown(() => AppPhoto.source = workingSource);

  Future<void> pumpPhoto(WidgetTester tester, String? url) async {
    await pumpComponent(tester, SizedBox.square(dimension: 84, child: AppPhoto(url)));
    // Resim gerçek zamanda çözülür; testin sahte saati onu ilerletmez.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }

  testWidgets('fotoğraf varsa resim simgesi görünmez', (tester) async {
    await pumpPhoto(tester, 'https://test/1');
    expect(find.byIcon(LucideIcons.image), findsNothing);
    expect(tester.getSize(find.byType(Image)), const Size.square(84));
  });

  testWidgets('fotoğraf yoksa ortada resim simgesi durur', (tester) async {
    await pumpPhoto(tester, null);
    expect(tester.getSize(find.byIcon(LucideIcons.image)), const Size.square(34));
  });

  testWidgets('yüklenemeyen fotoğraf, fotoğraf yokmuş gibi görünür', (tester) async {
    AppPhoto.source = (_) => MemoryImage(utf8.encode('bozuk'));
    await pumpPhoto(tester, 'https://test/1');
    expect(find.byIcon(LucideIcons.image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
