enum BoatSafetySeverity { normal, warning, emergency }

class BoatSafetyAssessment {
  static const double highTiltThresholdDegrees = 15;

  final double tiltAngleDegrees;
  final bool waterLeakDetected;

  const BoatSafetyAssessment({
    required this.tiltAngleDegrees,
    required this.waterLeakDetected,
  });

  bool get hasHighTilt => tiltAngleDegrees.abs() >= highTiltThresholdDegrees;

  BoatSafetySeverity get severity {
    if (waterLeakDetected) return BoatSafetySeverity.emergency;
    if (hasHighTilt) return BoatSafetySeverity.warning;
    return BoatSafetySeverity.normal;
  }

  String get title => switch (severity) {
    BoatSafetySeverity.normal => 'All Systems Normal',
    BoatSafetySeverity.warning => 'High Boat Tilt',
    BoatSafetySeverity.emergency => 'Water Leakage Detected',
  };

  String get message => switch (severity) {
    BoatSafetySeverity.normal => 'Boat is operating safely',
    BoatSafetySeverity.warning =>
      'Boat tilt is at or above ${highTiltThresholdDegrees.toStringAsFixed(0)}°',
    BoatSafetySeverity.emergency => 'Check the bilge for water ingress',
  };
}