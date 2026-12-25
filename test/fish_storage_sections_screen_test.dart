import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/screens/storage/fish_storage_screen.dart';
import 'package:sea_guardian_app/screens/storage/fish_storage_sections_screen.dart';

void main() {
  testWidgets('Fish Storage dashboard opens a separate history page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FishStorageScreen()),
    );
    await tester.pumpAndSettle();

    final historyTile = find.byKey(
      const ValueKey('fish-storage-history'),
    );
    await tester.ensureVisible(historyTile);
    await tester.tap(historyTile);
    await tester.pumpAndSettle();

    expect(find.text('Reading history'), findsOneWidget);
    expect(find.text('Temperature · °C'), findsOneWidget);
  });

  testWidgets('every storage workspace section opens as its own page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FishStorageSectionScreen(section: FishStorageSection.history),
      ),
    );

    expect(find.text('Temperature · °C'), findsOneWidget);
    expect(find.text('Minimum'), findsOneWidget);

    for (final section in FishStorageSection.values) {
      await tester.pumpWidget(
        MaterialApp(home: FishStorageSectionScreen(section: section)),
      );
      await tester.pumpAndSettle();
      expect(find.text(section.title), findsOneWidget);
    }
  });

  testWidgets('alerts can be acknowledged', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FishStorageSectionScreen(section: FishStorageSection.alerts),
      ),
    );

    expect(find.text('Temperature above target'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('acknowledge-FS-01')));
    await tester.pump();

    expect(find.byKey(const ValueKey('acknowledge-FS-01')), findsNothing);
    expect(find.text('Temperature above target'), findsOneWidget);
  });

  testWidgets('fish batches can be added with a valid weight', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FishStorageSectionScreen(section: FishStorageSection.batches),
      ),
    );

    await tester.tap(find.text('Add batch'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('batch-species')), 'Mackerel');
    await tester.enterText(find.byKey(const ValueKey('batch-weight')), '7.5');
    await tester.tap(find.text('Save batch'));
    await tester.pumpAndSettle();

    expect(find.text('Mackerel'), findsOneWidget);
    expect(find.text('7.5 kg'), findsOneWidget);
  });
}