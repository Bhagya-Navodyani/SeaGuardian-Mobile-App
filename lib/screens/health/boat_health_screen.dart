import 'package:flutter/material.dart';
import '../../models/project_module.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_trend_chart.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/viva_info_dialog.dart';

/// Screen: Boat Health Subsystem
/// Domain: Engine Telemetry, Thermal Monitoring & Fire Detection
/// Hardware: MAX6675 K-Type Thermocouple, Optical Flame Sensor, MQ-2 Smoke Detector, SW-420 Vibration Sensor.
class BoatHealthScreen extends StatefulWidget {
  const BoatHealthScreen({super.key});

  @override
  State<BoatHealthScreen> createState() => _BoatHealthScreenState();
}

class _BoatHealthScreenState extends State<BoatHealthScreen> {
  @override
  Widget build(BuildContext context) {
    final module = ProjectModule.allModules[3];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Boat Health'),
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

            // Top Warning Banner (Matching Image 7)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.statusWarningLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.statusWarning.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.statusWarning.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings_suggest_rounded,
                      color: AppTheme.statusWarning,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Engine Warning',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Engine temperature is high (92 °C)',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF92400E), size: 16),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 Telemetry Grid (Matching Image 7)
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
                  title: 'Engine Temperature',
                  value: '92 °C',
                  status: 'High',
                  statusColor: AppTheme.statusWarning,
                  statusBgColor: AppTheme.statusWarningLight,
                ),
                StatCard(
                  icon: Icons.cloud_outlined,
                  iconColor: Color(0xFF64748B),
                  title: 'Smoke Detection',
                  value: 'No Smoke',
                  status: 'Normal',
                  statusColor: AppTheme.statusGreen,
                  statusBgColor: AppTheme.statusGreenLight,
                ),
                StatCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: Color(0xFFEA580C),
                  title: 'Flame Detection',
                  value: 'No Flame',
                  status: 'Normal',
                  statusColor: AppTheme.statusGreen,
                  statusBgColor: AppTheme.statusGreenLight,
                ),
                StatCard(
                  icon: Icons.graphic_eq_rounded,
                  iconColor: Color(0xFF0284C7),
                  title: 'Vibration Level',
                  value: '0.8 mm/s',
                  status: 'Normal',
                  statusColor: AppTheme.statusGreen,
                  statusBgColor: AppTheme.statusGreenLight,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Engine Temperature Trend Chart Card (Matching Image 7)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Engine Temperature Trend (°C)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 16),
                  // Upward trend curve in red/coral
                  CustomTrendChart(
                    dataPoints: [38, 45, 52, 60, 68, 74, 82, 88, 92],
                    labels: ['8 AM', '10 AM', '12 PM', '2 PM', '4 PM'],
                    minY: 0,
                    maxY: 120,
                    lineColor: Color(0xFFEF4444),
                    gradientStartColor: Color(0x33EF4444),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Diagnostic Recommendation Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.build_circle_outlined, color: AppTheme.primaryBlue, size: 22),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Action Required: Throttle down engine RPM to 1,200 and verify seawater cooling intake strainer for weed blockage.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF334155),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
