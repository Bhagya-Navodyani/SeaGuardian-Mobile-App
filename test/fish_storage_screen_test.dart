import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/screens/storage/fish_storage_screen.dart';

void main() {
  testWidgets('labels sample sensor values and shows the assessed condition', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FishStorageScreen()),
    );
    await tester.pump();

    expect(
      find.text('Demo readings · Not connected to storage sensors'),
      findsOneWidget,
    );
    expect(find.text('Storage conditions normal'), findsOneWidget);
    expect(
      find.text('Shelf-life estimate needs calibrated sensor history'),
      findsOneWidget,
    );
  });

  testWidgets('marks the prediction chart as illustrative', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FishStorageScreen()),
    );
    await tester.pump();
    await tester.tap(find.text('Prediction'));
    await tester.pump();

    expect(find.text('Illustrative Spoilage Projection'), findsOneWidget);
    expect(
      find.text('Preview only. This curve is not calculated from sensor readings.'),
      findsOneWidget,
    );
    expect(find.text('AI Spoilage Risk Projection'), findsNothing);
  });
}