import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/models/fish_storage_assessment.dart';

void main() {
  group('FishStorageAssessment', () {
    final now = DateTime.utc(2026, 12, 23, 12);

    FishStorageReading reading({
      double? temperature = 2.8,
      bool? lidClosed = true,
      DateTime? sampledAt,
    }) => FishStorageReading(
      temperatureCelsius: temperature,
      lidClosed: lidClosed,
      sampledAt: sampledAt ?? now,
    );

    test('reports normal conditions at the configured target', () {
      final assessment = FishStorageAssessment.fromReading(
        reading(temperature: 4),
        now: now,
      );

      expect(assessment.status, FishStorageStatus.good);
    });

    test('warns when temperature rises above the target', () {
      final assessment = FishStorageAssessment.fromReading(
        reading(temperature: 4.1),
        now: now,
      );

      expect(assessment.status, FishStorageStatus.warning);
      expect(assessment.title, 'Storage temperature above target');
    });

    test('marks critical temperature at the critical threshold', () {
      final assessment = FishStorageAssessment.fromReading(
        reading(temperature: 8),
        now: now,
      );

      expect(assessment.status, FishStorageStatus.critical);
    });

    test('warns when the lid is open', () {
      final assessment = FishStorageAssessment.fromReading(
        reading(lidClosed: false),
        now: now,
      );

      expect(assessment.status, FishStorageStatus.warning);
      expect(assessment.title, 'Storage lid is open');
    });

    test('does not report good conditions for missing or stale readings', () {
      final unavailable = FishStorageAssessment.fromReading(
        reading(temperature: null),
        now: now,
      );
      final stale = FishStorageAssessment.fromReading(
        reading(sampledAt: now.subtract(const Duration(minutes: 3))),
        now: now,
      );

      expect(unavailable.status, FishStorageStatus.unavailable);
      expect(stale.status, FishStorageStatus.stale);
    });
  });
}