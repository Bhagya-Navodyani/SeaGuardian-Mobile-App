import 'package:flutter_test/flutter_test.dart';
import 'package:sea_guardian_app/models/boat_safety_assessment.dart';

void main() {
  group('BoatSafetyAssessment', () {
    test('reports normal conditions below the tilt threshold', () {
      const assessment = BoatSafetyAssessment(
        tiltAngleDegrees: 14.9,
        waterLeakDetected: false,
      );

      expect(assessment.severity, BoatSafetySeverity.normal);
      expect(assessment.hasHighTilt, isFalse);
    });

    test('reports high tilt at the threshold in either direction', () {
      const positiveTilt = BoatSafetyAssessment(
        tiltAngleDegrees: 15,
        waterLeakDetected: false,
      );
      const negativeTilt = BoatSafetyAssessment(
        tiltAngleDegrees: -16,
        waterLeakDetected: false,
      );

      expect(positiveTilt.severity, BoatSafetySeverity.warning);
      expect(negativeTilt.severity, BoatSafetySeverity.warning);
    });

    test('treats a water leak as an emergency regardless of tilt', () {
      const assessment = BoatSafetyAssessment(
        tiltAngleDegrees: 2.4,
        waterLeakDetected: true,
      );

      expect(assessment.severity, BoatSafetySeverity.emergency);
      expect(assessment.title, 'Water Leakage Detected');
    });
  });
}