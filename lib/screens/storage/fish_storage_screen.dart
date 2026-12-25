import 'package:flutter/material.dart';
import '../../models/fish_storage_assessment.dart';
import '../../models/project_module.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_trend_chart.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/viva_info_dialog.dart';

/// Screen: Fish Storage Module
/// Subsystem: Cargo Hold Cold Chain & Spoilage AI
/// Hardware: DS18B20 Waterproof Temp Sensor, DHT22 Humidity, MQ-7 / MQ-135 Gas Sensor, Magnetic Reed Switch.
class FishStorageScreen extends StatefulWidget {
  final FishStorageReading? reading;

  const FishStorageScreen({super.key, this.reading});

  @override
  State<FishStorageScreen> createState() => _FishStorageScreenState();
}

class _FishStorageScreenState extends State<FishStorageScreen> {
  int _selectedTabIndex = 0; // 0 = Live Data, 1 = Prediction
  late final DateTime _demoSampledAt = DateTime.now();

  FishStorageReading get _demoReading => FishStorageReading(
    temperatureCelsius: 2.8,
    humidityPercent: 68,
    carbonMonoxidePpm: 12,
    lidClosed: true,
    sampledAt: _demoSampledAt,
  );

  @override
  Widget build(BuildContext context) {
    final module = ProjectModule.allModules[2];
    final usesDemoReading = widget.reading == null;
    final reading = widget.reading ?? _demoReading;
    final assessment = FishStorageAssessment.fromReading(
      reading,
      now: DateTime.now(),
    );
    final sampledAt = reading.sampledAt;
    final sampledAtLabel = sampledAt == null
        ? 'Update time unavailable'
        : 'Updated ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(sampledAt.toLocal()))}';
    final statusColor = switch (assessment.status) {
      FishStorageStatus.good => AppTheme.statusGreen,
      FishStorageStatus.warning ||
      FishStorageStatus.stale ||
      FishStorageStatus.unavailable => AppTheme.statusWarning,
      FishStorageStatus.critical => AppTheme.statusDanger,
    };
    final statusBackground = switch (assessment.status) {
      FishStorageStatus.good => AppTheme.statusGreenLight,
      FishStorageStatus.warning ||
      FishStorageStatus.stale ||
      FishStorageStatus.unavailable => AppTheme.statusWarningLight,
      FishStorageStatus.critical => AppTheme.statusDangerLight,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fish Storage'),
        actions: [
          IconButton(
            tooltip: 'System Architecture',
            icon: const Icon(Icons.info_outline_rounded, color: AppTheme.primaryBlue),
            onPressed: () => VivaInfoSheet.show(context, module),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, color: Color(0xFF475569)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        usesDemoReading
                          ? 'Demo readings · Not connected to storage sensors'
                          : 'Reading supplied by app · sensor connection unverified',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    sampledAtLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Segmented Tab Switcher (Live Data vs Prediction)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 0 ? AppTheme.primaryBlue : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Live Data',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedTabIndex == 0 ? Colors.white : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 1 ? AppTheme.primaryBlue : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Prediction',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedTabIndex == 1 ? Colors.white : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_selectedTabIndex == 0) ...[
              // 2x2 Sensor Metrics Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  StatCard(
                    icon: Icons.thermostat_rounded,
                    iconColor: Color(0xFFEF4444),
                    title: 'Temperature',
                    value: reading.temperatureCelsius == null
                        ? 'Unavailable'
                        : '${reading.temperatureCelsius} °C',
                    status: switch (assessment.status) {
                      FishStorageStatus.good => 'Good',
                      FishStorageStatus.warning => 'Check',
                      FishStorageStatus.critical => 'Critical',
                      FishStorageStatus.stale => 'Stale',
                      FishStorageStatus.unavailable => 'Unavailable',
                    },
                    statusColor: statusColor,
                    statusBgColor: statusBackground,
                  ),
                  StatCard(
                    icon: Icons.water_drop_rounded,
                    iconColor: Color(0xFF0284C7),
                    title: 'Humidity',
                    value: reading.humidityPercent == null
                        ? 'Unavailable'
                        : '${reading.humidityPercent} %',
                    status: reading.humidityPercent == null
                        ? 'No data'
                        : usesDemoReading ? 'Demo' : 'Reading',
                    statusColor: AppTheme.textSecondary,
                    statusBgColor: const Color(0xFFF1F5F9),
                  ),
                  StatCard(
                    icon: Icons.lock_outline_rounded,
                    iconColor: Color(0xFF64748B),
                    title: 'Gas Level (CO)',
                    value: reading.carbonMonoxidePpm == null
                        ? 'Unavailable'
                        : '${reading.carbonMonoxidePpm} ppm',
                    status: reading.carbonMonoxidePpm == null
                        ? 'No data'
                        : usesDemoReading ? 'Demo' : 'Reading',
                    statusColor: AppTheme.textSecondary,
                    statusBgColor: const Color(0xFFF1F5F9),
                  ),
                  StatCard(
                    icon: Icons.inventory_2_rounded,
                    iconColor: Color(0xFF10B981),
                    title: 'Lid Status',
                    value: reading.lidClosed == null
                        ? 'Unavailable'
                        : reading.lidClosed! ? 'Closed' : 'Open',
                    status: reading.lidClosed == null
                        ? 'No data'
                        : reading.lidClosed!
                          ? usesDemoReading ? 'Demo' : 'Reading'
                          : 'Check',
                    statusColor: reading.lidClosed == false
                        ? AppTheme.statusWarning
                        : AppTheme.textSecondary,
                    statusBgColor: reading.lidClosed == false
                        ? AppTheme.statusWarningLight
                        : const Color(0xFFF1F5F9),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Temperature Trend Chart Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Temperature Trend (°C)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Canvas drawn trend
                    const CustomTrendChart(
                      dataPoints: [7.2, 7.8, 8.2, 5.4, 6.2, 5.1, 7.0, 6.5, 6.0, 7.1],
                      labels: ['8 AM', '10 AM', '12 PM', '2 PM', '4 PM'],
                      minY: 0,
                      maxY: 12,
                      lineColor: Color(0xFF1E88E5),
                      gradientStartColor: Color(0x331E88E5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Condition & Shelf Life Banner (Matching Image 6)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      assessment.status == FishStorageStatus.good
                          ? Icons.verified_user_rounded
                          : Icons.warning_amber_rounded,
                      color: statusColor,
                      size: 28,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assessment.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                          Text(
                            assessment.detail,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Shelf-life estimate needs calibrated sensor history',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Prediction Tab Content
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Illustrative Spoilage Projection',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Preview only. This curve is not calculated from sensor readings.',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    // Prediction chart
                    const CustomTrendChart(
                      dataPoints: [98, 94, 88, 82, 75, 68, 62],
                      labels: ['Day 1', 'Day 2', 'Day 3', 'Day 4', 'Day 5'],
                      minY: 40,
                      maxY: 100,
                      lineColor: Color(0xFF10B981),
                      gradientStartColor: Color(0x3310B981),
                      yAxisUnit: '%',
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFB45309)),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'A shelf-life recommendation needs calibrated sensor history and a validated model.',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
