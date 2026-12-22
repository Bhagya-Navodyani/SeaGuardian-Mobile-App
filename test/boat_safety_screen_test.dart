import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/screens/safety/boat_safety_screen.dart';

void main() {
  testWidgets('shows the status derived from the current safety readings', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: BoatSafetyScreen()),
    );
    await tester.pump();

    expect(find.text('All Systems Normal'), findsOneWidget);
    expect(find.text('Boat is operating safely'), findsOneWidget);
    expect(find.text('2.4°'), findsOneWidget);
    expect(find.text('No Leak'), findsOneWidget);
  });

  testWidgets('labels SOS as a local request, not a broadcast', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BoatSafetyScreen()),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Send SOS'));
    await tester.tap(find.text('Send SOS'));
    await tester.pump();

    expect(find.text('Send SOS Beacon?'), findsOneWidget);
    expect(find.textContaining('prepares a local emergency request'), findsOneWidget);

    await tester.tap(find.text('CONFIRM SOS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('SOS Request Prepared'), findsOneWidget);
    expect(find.text('SOS request prepared locally. Not transmitted.'), findsOneWidget);
  });
}