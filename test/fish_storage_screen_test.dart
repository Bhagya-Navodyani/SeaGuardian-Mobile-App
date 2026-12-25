import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/models/fish_storage_assessment.dart';
import 'package:sea_guardian_app/screens/storage/fish_storage_screen.dart';

void main() {
  testWidgets('labels sample sensor values and shows the assessed condition', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FishStorageScreen()));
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
    await tester.pumpWidget(const MaterialApp(home: FishStorageScreen()));
    await tester.pump();
    await tester.tap(find.text('Prediction'));
    await tester.pump();

    expect(find.text('Illustrative Spoilage Projection'), findsOneWidget);
    expect(
      find.text(
        'Preview only. This curve is not calculated from sensor readings.',
      ),
      findsOneWidget,
    );
    expect(find.text('AI Spoilage Risk Projection'), findsNothing);
  });

  testWidgets('shows a critical assessment for a supplied hot reading', (
    tester,
  ) async {
    final sampledAt = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: FishStorageScreen(
          reading: FishStorageReading(
            temperatureCelsius: 8,
            humidityPercent: 68,
            carbonMonoxidePpm: 12,
            lidClosed: true,
            sampledAt: sampledAt,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Storage temperature critical'), findsOneWidget);
    expect(find.text('CRITICAL'), findsOneWidget);
    expect(find.textContaining('Reading supplied by app'), findsOneWidget);
  });

  testWidgets('shows stale supplied readings as stale, not good', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FishStorageScreen(
          reading: FishStorageReading(
            temperatureCelsius: 2.8,
            sampledAt: DateTime.now().subtract(const Duration(minutes: 3)),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Storage data is stale'), findsOneWidget);
    expect(find.text('STALE'), findsOneWidget);
    expect(find.text('Storage conditions normal'), findsNothing);
  });

  testWidgets('fits the metric cards on a narrow phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: FishStorageScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Current temperature'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('Gas Level (CO)'), findsOneWidget);
    expect(find.text('Lid Status'), findsOneWidget);
    final layoutException = tester.takeException();
    expect(layoutException, isNull, reason: '$layoutException');
  });
}
