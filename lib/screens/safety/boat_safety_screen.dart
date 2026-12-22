import 'package:flutter/material.dart';
import '../../models/boat_safety_assessment.dart';
import '../../models/project_module.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/viva_info_dialog.dart';
import '../../widgets/google_nautical_map.dart';

/// Screen: Boat Safety Subsystem
/// Domain: Hull Incline, Bilge Water Ingress & SOS Distress
/// Hardware: MPU-6050 Gyroscope/Accelerometer (Tilt Angle), Bilge Water Level Sensor, GPS Neo-6M.
class BoatSafetyScreen extends StatefulWidget {
  const BoatSafetyScreen({super.key});

  @override
  State<BoatSafetyScreen> createState() => _BoatSafetyScreenState();
}

class _BoatSafetyScreenState extends State<BoatSafetyScreen> {
  bool _sosTriggered = false;
  final double _tiltAngle = 2.4;
  final bool _waterLeak = false;

  void _triggerSos() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.statusDanger, size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Send SOS Beacon?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: const Text(
          'This prepares a local emergency request. Actual transmission requires the Communication subsystem.\n\n'
          'Vessel: BOAT-001\n'
          'Coordinates: 6.9271° N, 79.8612° E',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.statusDanger),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _sosTriggered = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppTheme.statusDanger,
                  content: Text('SOS request prepared locally. Not transmitted.'),
                ),
              );
            },
            icon: const Icon(Icons.sos),
            label: const Text('CONFIRM SOS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final module = ProjectModule.allModules[0];
    final assessment = BoatSafetyAssessment(
      tiltAngleDegrees: _tiltAngle,
      waterLeakDetected: _waterLeak,
    );
    final isEmergency = _sosTriggered ||
        assessment.severity == BoatSafetySeverity.emergency;
    final statusColor = switch (assessment.severity) {
      BoatSafetySeverity.normal => AppTheme.statusGreen,
      BoatSafetySeverity.warning => AppTheme.statusWarning,
      BoatSafetySeverity.emergency => AppTheme.statusDanger,
    };
    final statusBackground = switch (assessment.severity) {
      BoatSafetySeverity.normal => AppTheme.statusGreenLight,
      BoatSafetySeverity.warning => AppTheme.statusWarningLight,
      BoatSafetySeverity.emergency => AppTheme.statusDangerLight,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Boat Safety'),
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

            // Top Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _sosTriggered ? AppTheme.statusDangerLight : statusBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (_sosTriggered ? AppTheme.statusDanger : statusColor)
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _sosTriggered ? AppTheme.statusDanger : statusColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isEmergency
                          ? Icons.warning_rounded
                          : assessment.severity == BoatSafetySeverity.warning
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sosTriggered ? 'SOS Request Prepared' : assessment.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _sosTriggered
                                ? AppTheme.statusDanger
                                : statusColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _sosTriggered
                              ? 'Broadcast requires Communication integration'
                              : assessment.message,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _sosTriggered
                                ? AppTheme.statusDanger
                                : statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 Telemetry Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                const StatCard(
                  icon: Icons.location_on_rounded,
                  iconColor: Color(0xFF1E88E5),
                  title: 'GPS Location',
                  value: '6.9271° N',
                  status: '79.8612° E',
                  statusColor: AppTheme.primaryDark,
                  statusBgColor: Color(0xFFE3F2FD),
                ),
                StatCard(
                  icon: Icons.show_chart_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'Boat Tilt',
                  value: '$_tiltAngle°',
                    status: assessment.hasHighTilt ? 'High Tilt' : 'Normal',
                    statusColor: assessment.hasHighTilt
                      ? AppTheme.statusWarning
                      : AppTheme.statusGreen,
                    statusBgColor: assessment.hasHighTilt
                      ? AppTheme.statusWarningLight
                      : AppTheme.statusGreenLight,
                ),
                StatCard(
                  icon: Icons.water_drop_rounded,
                  iconColor: const Color(0xFF0284C7),
                  title: 'Water Leakage',
                  value: _waterLeak ? 'Leak Detected' : 'No Leak',
                  status: _waterLeak ? 'Critical' : 'Normal',
                  statusColor: _waterLeak ? AppTheme.statusDanger : AppTheme.statusGreen,
                  statusBgColor: _waterLeak ? AppTheme.statusDangerLight : AppTheme.statusGreenLight,
                ),
                const StatCard(
                  icon: Icons.thermostat_rounded,
                  iconColor: Color(0xFFE11D48),
                  title: 'Hull Temperature',
                  value: '28.5 °C',
                  status: 'Normal',
                  statusColor: AppTheme.statusGreen,
                  statusBgColor: AppTheme.statusGreenLight,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // SOS Emergency Button
            GestureDetector(
              onLongPress: _triggerSos,
              onTap: _triggerSos,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sos_rounded, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Send SOS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Tap to prepare an emergency request',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Live Location Map Preview
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Live Location',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.fullscreen_rounded, size: 22, color: Color(0xFF64748B)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  // Nautical Sea Map Canvas Simulation
                  Container(
                    height: 160,
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: const GoogleNauticalMap(
                        height: 160,
                        showControls: false,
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
