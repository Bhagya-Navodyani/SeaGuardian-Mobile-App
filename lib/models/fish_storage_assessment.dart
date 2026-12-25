enum FishStorageStatus { unavailable, stale, good, warning, critical }

class FishStorageReading {
  final double? temperatureCelsius;
  final double? humidityPercent;
  final double? carbonMonoxidePpm;
  final bool? lidClosed;
  final DateTime? sampledAt;

  const FishStorageReading({
    this.temperatureCelsius,
    this.humidityPercent,
    this.carbonMonoxidePpm,
    this.lidClosed,
    this.sampledAt,
  });
}

class FishStorageAssessment {
  static const double targetTemperatureMaxCelsius = 4;
  static const double criticalTemperatureCelsius = 8;
  static const Duration staleAfter = Duration(minutes: 2);

  final FishStorageStatus status;
  final String title;
  final String detail;

  const FishStorageAssessment._({
    required this.status,
    required this.title,
    required this.detail,
  });

  factory FishStorageAssessment.fromReading(
    FishStorageReading reading, {
    required DateTime now,
  }) {
    final temperature = reading.temperatureCelsius;
    final sampledAt = reading.sampledAt;

    if (temperature == null || !temperature.isFinite || sampledAt == null) {
      return const FishStorageAssessment._(
        status: FishStorageStatus.unavailable,
        title: 'Storage data unavailable',
        detail: 'Waiting for a valid temperature reading',
      );
    }

    if (now.isBefore(sampledAt) || now.difference(sampledAt) > staleAfter) {
      return const FishStorageAssessment._(
        status: FishStorageStatus.stale,
        title: 'Storage data is stale',
        detail: 'Check the sensor connection before relying on this reading',
      );
    }

    if (temperature >= criticalTemperatureCelsius) {
      return const FishStorageAssessment._(
        status: FishStorageStatus.critical,
        title: 'Storage temperature critical',
        detail: 'Temperature is at or above 8°C',
      );
    }

    if (temperature > targetTemperatureMaxCelsius || reading.lidClosed == false) {
      return FishStorageAssessment._(
        status: FishStorageStatus.warning,
        title: reading.lidClosed == false
            ? 'Storage lid is open'
            : 'Storage temperature above target',
        detail: reading.lidClosed == false
            ? 'Close the lid and check the storage temperature'
            : 'Temperature is above the 4°C target',
      );
    }

    return const FishStorageAssessment._(
      status: FishStorageStatus.good,
      title: 'Storage conditions normal',
      detail: 'Temperature is within the configured target range',
    );
  }
}