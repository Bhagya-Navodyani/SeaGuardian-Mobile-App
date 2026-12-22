import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Screen: Maritime Trip & Catch Reports
/// Generates trip performance summaries, cold storage maintenance history, and diagnostic logs.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voyage & Sensor Reports'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Current Trip Summary Card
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
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Active Voyage #VY-2026-08',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    Chip(
                      label: Text('In Progress',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                      backgroundColor: Color(0xFFDBEAFE),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MetricItem(label: 'Departure', value: '05:30 AM'),
                    _MetricItem(label: 'Distance', value: '42.8 NM'),
                    _MetricItem(label: 'Avg Speed', value: '7.8 kts'),
                    _MetricItem(label: 'Storage Temp', value: '2.8 °C'),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    side: const BorderSide(color: AppTheme.primaryBlue),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export Telemetry Log (CSV/PDF)'),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Voyage report compiled and saved to device.')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Module Historical Logs',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),

          _logTile(
            title: 'Hull Stability & Bilge Water Log',
            subtitle: '12 data records logged • 0 critical tilt spikes',
            icon: Icons.health_and_safety_rounded,
            color: const Color(0xFF1E88E5),
          ),
          _logTile(
            title: 'Communication & Mesh Packet Log',
            subtitle: '148 mesh packets forwarded • LoRa RSSI avg -88dBm',
            icon: Icons.cell_tower,
            color: const Color(0xFF10B981),
          ),
          _logTile(
            title: 'Fish Cold Chain Freshness Log',
            subtitle: 'Quality score: 92% • Estimated shelf life: 3.5 days',
            icon: Icons.set_meal,
            color: const Color(0xFFF59E0B),
          ),
          _logTile(
            title: 'Engine Health & Thermal Diagnostic Log',
            subtitle: 'Peak temp: 92°C • 1 warning alert logged at 09:18 AM',
            icon: Icons.engineering,
            color: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _logTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          trailing: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF94A3B8)),
          onTap: () {},
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;

  const _MetricItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
      ],
    );
  }
}
