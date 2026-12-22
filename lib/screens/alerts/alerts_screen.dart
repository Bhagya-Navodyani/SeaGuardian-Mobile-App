import 'package:flutter/material.dart';
import '../../models/alert_model.dart';
import '../../theme/app_theme.dart';

/// Screen 8: Alerts & Notifications Screen
/// Aggregates real-time events and fault conditions across vessel telemetry subsystems.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _selectedFilter = 'All';

  final List<AlertItem> _allAlerts = const [
    AlertItem(
      id: 'ALT-101',
      title: 'Water leakage detected',
      module: 'Boat Safety',
      subsystem: 'Hull Bilge Float Sensor',
      time: '10:24 AM',
      severity: AlertSeverity.emergency,
      description: 'Bilge sensor detected abnormal water inflow of 3.2 L/min in aft compartment.',
    ),
    AlertItem(
      id: 'ALT-102',
      title: 'Engine temperature high',
      module: 'Boat Health',
      subsystem: 'Thermal Thermocouple',
      time: '09:18 AM',
      severity: AlertSeverity.warning,
      description: 'Engine cylinder head thermocouple surpassed safety operating limit (92 °C).',
    ),
    AlertItem(
      id: 'ALT-103',
      title: 'Fish storage temperature high',
      module: 'Fish Storage',
      subsystem: 'Cold Hold Sensor',
      time: '08:45 AM',
      severity: AlertSeverity.warning,
      description: 'Internal fish hold temperature rose to 4.5 °C; consider ice top-up.',
    ),
    AlertItem(
      id: 'ALT-104',
      title: 'Communication signal weak',
      module: 'Communication',
      subsystem: 'LoRa 433MHz Gateway',
      time: '08:20 AM',
      severity: AlertSeverity.warning,
      description: 'LoRa RSSI dropped below -110 dBm. Switching to secondary multi-hop peer.',
    ),
    AlertItem(
      id: 'ALT-105',
      title: 'Manual SOS triggered',
      module: 'Boat Safety',
      subsystem: 'Emergency Beacon',
      time: 'Yesterday 04:12 PM',
      severity: AlertSeverity.emergency,
      description: 'Vessel distress beacon triggered manually by crew at 6.9271° N, 79.8612° E.',
    ),
    AlertItem(
      id: 'ALT-106',
      title: 'System status normal',
      module: 'Telemetry Bus',
      subsystem: 'ESP32 Diagnostic Self-Test',
      time: 'Yesterday 01:30 PM',
      severity: AlertSeverity.info,
      description: 'All telemetry modules passed hardware self-test diagnostic over I2C/SPI bus.',
    ),
  ];

  List<AlertItem> get _filteredAlerts {
    if (_selectedFilter == 'All') return _allAlerts;
    if (_selectedFilter == 'Emergency') {
      return _allAlerts.where((a) => a.severity == AlertSeverity.emergency).toList();
    }
    if (_selectedFilter == 'Warning') {
      return _allAlerts.where((a) => a.severity == AlertSeverity.warning).toList();
    }
    return _allAlerts.where((a) => a.severity == AlertSeverity.info).toList();
  }

  void _showAlertDetail(AlertItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: item.backgroundColor, shape: BoxShape.circle),
              child: Icon(item.icon, color: item.color, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System: ${item.module}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            Text('Subsystem: ${item.subsystem}',
                style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            Text('Time: ${item.time}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            const Divider(height: 20),
            Text(item.description, style: const TextStyle(fontSize: 13, height: 1.4)),
          ],
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('DISMISS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts & Notifications'),
      ),
      body: Column(
        children: [
          // Filter Chips Row (All, Emergency, Warning, Info)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: ['All', 'Emergency', 'Warning', 'Info'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryBlue,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (val) {
                      if (val) setState(() => _selectedFilter = filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Alerts List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _filteredAlerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final alert = _filteredAlerts[index];
                return InkWell(
                  onTap: () => _showAlertDetail(alert),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Severity Icon Container
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: alert.backgroundColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(alert.icon, color: alert.color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        // Title & Subsystem
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${alert.module} • ${alert.subsystem}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Timestamp & Chevron
                        Row(
                          children: [
                            Text(
                              alert.time,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
