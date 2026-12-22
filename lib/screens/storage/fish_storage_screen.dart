import 'package:flutter/material.dart';
import '../../models/project_module.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_trend_chart.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/viva_info_dialog.dart';

/// Screen: Fish Storage Module
/// Subsystem: Cargo Hold Cold Chain & Spoilage AI
/// Hardware: DS18B20 Waterproof Temp Sensor, DHT22 Humidity, MQ-7 / MQ-135 Gas Sensor, Magnetic Reed Switch.
class FishStorageScreen extends StatefulWidget {
  const FishStorageScreen({super.key});

  @override
  State<FishStorageScreen> createState() => _FishStorageScreenState();
}

class _FishStorageScreenState extends State<FishStorageScreen> {
  int _selectedTabIndex = 0; // 0 = Live Data, 1 = Prediction

  @override
  Widget build(BuildContext context) {
    final module = ProjectModule.allModules[2];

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
                children: const [
                  StatCard(
                    icon: Icons.thermostat_rounded,
                    iconColor: Color(0xFFEF4444),
                    title: 'Temperature',
                    value: '2.8 °C',
                    status: 'Good',
                    statusColor: AppTheme.statusGreen,
                    statusBgColor: AppTheme.statusGreenLight,
                  ),
                  StatCard(
                    icon: Icons.water_drop_rounded,
                    iconColor: Color(0xFF0284C7),
                    title: 'Humidity',
                    value: '68 %',
                    status: 'Good',
                    statusColor: AppTheme.statusGreen,
                    statusBgColor: AppTheme.statusGreenLight,
                  ),
                  StatCard(
                    icon: Icons.lock_outline_rounded,
                    iconColor: Color(0xFF64748B),
                    title: 'Gas Level (CO)',
                    value: '12 ppm',
                    status: 'Normal',
                    statusColor: AppTheme.statusGreen,
                    statusBgColor: AppTheme.statusGreenLight,
                  ),
                  StatCard(
                    icon: Icons.inventory_2_rounded,
                    iconColor: Color(0xFF10B981),
                    title: 'Lid Status',
                    value: 'Closed',
                    status: 'Secure',
                    statusColor: AppTheme.statusGreen,
                    statusBgColor: AppTheme.statusGreenLight,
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
                  color: AppTheme.statusGreenLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.statusGreen.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: AppTheme.statusGreen,
                      size: 28,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fish Storage Condition: Good',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF065F46),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Estimated Remaining Shelf Life: 3 - 4 days',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF047857),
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
                      'AI Spoilage Risk Projection',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Predicted quality degradation curve based on ice melting rate, opening frequency, and volatile gas build-up.',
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
                              'Recommendation: Add 20kg crushed ice before 06:00 PM to prolong freshness for an additional 48 hours.',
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
