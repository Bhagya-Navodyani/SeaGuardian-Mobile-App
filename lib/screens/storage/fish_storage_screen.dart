import 'package:flutter/material.dart';

import '../../models/fish_storage_assessment.dart';
import '../../models/project_module.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_trend_chart.dart';
import '../../widgets/viva_info_dialog.dart';
import 'fish_storage_sections_screen.dart';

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
    final temperature = reading.temperatureCelsius;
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
      backgroundColor: const Color(0xFFEAF3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B4D91),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Fish Storage',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'System Architecture',
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
            onPressed: () => VivaInfoSheet.show(context, module),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 66,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEBFF),
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              _openSection(FishStorageSection.history);
            case 2:
              _openSection(FishStorageSection.alerts);
            case 3:
              _openSection(FishStorageSection.sensors);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.sensors_rounded),
            label: 'Sensors',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 10 * (1 - value)),
                  child: child,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/module_fish_storage.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.28, -0.18),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xEE082D57),
                              Color(0xB80B4D91),
                              Color(0x3810182A),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 16,
                        child: const Text(
                          'COLD CHAIN',
                          style: TextStyle(
                            color: Color(0xFF9CE8F1),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.38),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            usesDemoReading ? 'DEMO DATA' : 'APP READING',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fish storage',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Icon(
                                  Icons.thermostat_rounded,
                                  color: Color(0xFF9CE8F1),
                                  size: 25,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Current temperature',
                                        style: TextStyle(
                                          color: Color(0xFFD8E9F7),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        temperature == null ||
                                                !temperature.isFinite
                                            ? '-- °C'
                                            : '${temperature.toStringAsFixed(1)} °C',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 29,
                                          height: 1.05,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(bottom: 3),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    assessment.status.name.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value:
                                    temperature == null || !temperature.isFinite
                                    ? 0
                                    : (temperature / 8)
                                          .clamp(0.0, 1.0)
                                          .toDouble(),
                                minHeight: 5,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.28,
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF65E5C0),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '0 °C',
                                  style: TextStyle(
                                    color: Color(0xFFE2F2F5),
                                    fontSize: 9,
                                  ),
                                ),
                                Text(
                                  'Target ≤4 °C',
                                  style: TextStyle(
                                    color: Color(0xFFE2F2F5),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Critical ≥8 °C',
                                  style: TextStyle(
                                    color: Color(0xFFE2F2F5),
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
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
                          color: _selectedTabIndex == 0
                              ? AppTheme.primaryBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Live Data',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedTabIndex == 0
                                  ? Colors.white
                                  : const Color(0xFF64748B),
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
                          color: _selectedTabIndex == 1
                              ? AppTheme.primaryBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Prediction',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedTabIndex == 1
                                  ? Colors.white
                                  : const Color(0xFF64748B),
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
              Row(
                children: [
                  Expanded(
                    child: _AnimatedStorageMetric(
                      index: 0,
                      child: _StorageMiniMetric(
                        icon: Icons.water_drop_rounded,
                        title: 'Humidity',
                        value: reading.humidityPercent == null
                            ? '-- %'
                            : '${reading.humidityPercent!.toStringAsFixed(0)} %',
                        status: reading.humidityPercent == null
                            ? 'No data'
                            : usesDemoReading
                            ? 'Demo'
                            : 'Reading',
                        color: const Color(0xFF087FC0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AnimatedStorageMetric(
                      index: 1,
                      child: _StorageMiniMetric(
                        icon: Icons.air_rounded,
                        title: 'Gas Level (CO)',
                        value: reading.carbonMonoxidePpm == null
                            ? '-- ppm'
                            : '${reading.carbonMonoxidePpm!.toStringAsFixed(0)} ppm',
                        status: reading.carbonMonoxidePpm == null
                            ? 'No data'
                            : usesDemoReading
                            ? 'Demo'
                            : 'Reading',
                        color: const Color(0xFF7253D6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AnimatedStorageMetric(
                      index: 2,
                      child: _StorageMiniMetric(
                        icon: Icons.inventory_2_rounded,
                        title: 'Lid Status',
                        value: reading.lidClosed == null
                            ? 'Unknown'
                            : reading.lidClosed!
                            ? 'Closed'
                            : 'Open',
                        status: reading.lidClosed == null
                            ? 'No data'
                            : usesDemoReading
                            ? 'Demo'
                            : 'Reading',
                        color: const Color(0xFF159B77),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      assessment.status == FishStorageStatus.good
                          ? Icons.verified_user_rounded
                          : Icons.warning_amber_rounded,
                      color: statusColor,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assessment.title,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            assessment.detail,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Shelf-life estimate needs calibrated sensor history',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: statusColor),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Quick access',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StorageQuickAction(
                      icon: Icons.history_rounded,
                      label: 'History',
                      onTap: () => _openSection(FishStorageSection.history),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StorageQuickAction(
                      icon: Icons.notifications_active_outlined,
                      label: 'Alerts',
                      onTap: () => _openSection(FishStorageSection.alerts),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StorageQuickAction(
                      icon: Icons.sensors_rounded,
                      label: 'Sensors',
                      onTap: () => _openSection(FishStorageSection.sensors),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StorageQuickAction(
                      icon: Icons.inventory_2_outlined,
                      label: 'Batches',
                      onTap: () => _openSection(FishStorageSection.batches),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Temperature trend',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F1FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'DEMO',
                            style: TextStyle(
                              color: AppTheme.primaryBlue,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Canvas drawn trend
                    const CustomTrendChart(
                      dataPoints: [
                        7.2,
                        7.8,
                        8.2,
                        5.4,
                        6.2,
                        5.1,
                        7.0,
                        6.5,
                        6.0,
                        7.1,
                      ],
                      labels: ['8 AM', '10 AM', '12 PM', '2 PM', '4 PM'],
                      minY: 0,
                      maxY: 12,
                      lineColor: Color(0xFF1E88E5),
                      gradientStartColor: Color(0x331E88E5),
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
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Preview only. This curve is not calculated from sensor readings.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                        height: 1.4,
                      ),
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
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            color: Color(0xFFB45309),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'A shelf-life recommendation needs calibrated sensor history and a validated model.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            FishStorageToolsPanel(onOpen: _openSection),
          ],
        ),
      ),
    );
  }

  void _openSection(FishStorageSection section) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (context, animation, secondaryAnimation) =>
            FishStorageSectionScreen(section: section),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedStorageMetric extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedStorageMetric({required this.index, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 260 + index * 55),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - value)),
        child: child,
      ),
    ),
    child: child,
  );
}

class _StorageMiniMetric extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String status;
  final Color color;

  const _StorageMiniMetric({
    required this.icon,
    required this.title,
    required this.value,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 104),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFD7E6F7)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF174873).withValues(alpha: 0.06),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _StorageQuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StorageQuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD7E6F7)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 19),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
