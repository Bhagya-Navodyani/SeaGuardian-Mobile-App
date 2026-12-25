import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/custom_trend_chart.dart';

enum FishStorageSection {
  history('Reading history', 'Temperature timeline and ranges', Icons.show_chart_rounded),
  alerts('Storage alerts', 'Review and acknowledge events', Icons.notifications_active_outlined),
  sensors('Sensor health', 'Connection and calibration status', Icons.sensors_rounded),
  offline('Offline queue', 'Local readings awaiting sync', Icons.cloud_off_outlined),
  batches('Fish batches', 'Track catch lots in this trip', Icons.inventory_2_outlined),
  shelfLife('Shelf-life planner', 'Freshness estimate readiness', Icons.hourglass_bottom_rounded);

  const FishStorageSection(this.title, this.subtitle, this.icon);

  final String title;
  final String subtitle;
  final IconData icon;
}

class FishStorageToolsPanel extends StatelessWidget {
  final ValueChanged<FishStorageSection> onOpen;

  const FishStorageToolsPanel({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Storage workspace',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      const Text(
        'Records, alerts and hold management',
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      const SizedBox(height: 12),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 600 ? 3 : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: FishStorageSection.values.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 92,
            ),
            itemBuilder: (context, index) {
              final section = FishStorageSection.values[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 220 + index * 45),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - value)),
                    child: child,
                  ),
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    key: ValueKey('fish-storage-${section.name}'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onOpen(section),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(section.icon, color: AppTheme.primaryBlue, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  section.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  section.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 18, color: AppTheme.textMuted),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    ],
  );
}

class FishStorageSectionScreen extends StatelessWidget {
  final FishStorageSection section;

  const FishStorageSectionScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context) => switch (section) {
    FishStorageSection.history => const _HistoryPage(),
    FishStorageSection.alerts => const _AlertsPage(),
    FishStorageSection.sensors => const _SensorsPage(),
    FishStorageSection.offline => const _OfflineQueuePage(),
    FishStorageSection.batches => const _BatchesPage(),
    FishStorageSection.shelfLife => const _ShelfLifePage(),
  };
}

class _SectionPage extends StatelessWidget {
  final String title;
  final String eyebrow;
  final List<Widget> children;

  const _SectionPage({
    required this.title,
    required this.eyebrow,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.primaryBlue,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class _PreviewNotice extends StatelessWidget {
  final String text;

  const _PreviewNotice(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFCBD5E1)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.science_outlined, color: AppTheme.textSecondary, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
      ],
    ),
  );
}

class _HistoryPage extends StatefulWidget {
  const _HistoryPage();

  @override
  State<_HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<_HistoryPage> {
  String _range = '24 hours';

  List<double> get _values => _range == '24 hours'
      ? const [3.1, 3.0, 3.4, 3.7, 4.1, 3.9, 3.5, 3.2]
      : const [2.8, 3.0, 3.2, 3.6, 4.2, 3.9, 3.4];

  @override
  Widget build(BuildContext context) {
    final values = _values;
    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final average = values.reduce((a, b) => a + b) / values.length;

    return _SectionPage(
      title: 'Reading history',
      eyebrow: 'Temperature trend',
      children: [
        const _PreviewNotice('Illustrative readings only · storage sensors are not connected'),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: '24 hours', label: Text('24 hours')),
            ButtonSegment(value: '7 days', label: Text('7 days')),
          ],
          selected: {_range},
          onSelectionChanged: (selection) => setState(() => _range = selection.first),
        ),
        const SizedBox(height: 16),
        _Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Temperature · °C', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              CustomTrendChart(
                dataPoints: values,
                labels: _range == '24 hours'
                    ? const ['00', '04', '08', '12', '16', '20']
                    : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                minY: 0,
                maxY: 10,
                lineColor: AppTheme.primaryBlue,
                gradientStartColor: const Color(0x332E86C1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _MetricTile(label: 'Minimum', value: '${minimum.toStringAsFixed(1)}°C')),
            const SizedBox(width: 8),
            Expanded(child: _MetricTile(label: 'Average', value: '${average.toStringAsFixed(1)}°C')),
            const SizedBox(width: 8),
            Expanded(child: _MetricTile(label: 'Maximum', value: '${maximum.toStringAsFixed(1)}°C')),
          ],
        ),
      ],
    );
  }
}

class _AlertsPage extends StatefulWidget {
  const _AlertsPage();

  @override
  State<_AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<_AlertsPage> {
  String _filter = 'All';
  final Set<String> _acknowledged = {};
  final List<_StorageAlert> _alerts = const [
    _StorageAlert('FS-01', 'Temperature above target', '4.6°C · 10:42 AM', true),
    _StorageAlert('FS-02', 'Lid left open', 'Open for 6 min · 09:18 AM', false),
    _StorageAlert('FS-03', 'Gas sensor reading', '12 ppm · Yesterday', false),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _alerts.where((alert) {
      if (_filter == 'Active') return !_acknowledged.contains(alert.id);
      if (_filter == 'Acknowledged') return _acknowledged.contains(alert.id);
      return true;
    }).toList();

    return _SectionPage(
      title: 'Storage alerts',
      eyebrow: 'Event review',
      children: [
        const _PreviewNotice('Sample events · thresholds and sensor events need hardware validation'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: ['All', 'Active', 'Acknowledged'].map((filter) => ChoiceChip(
            label: Text(filter),
            selected: _filter == filter,
            onSelected: (_) => setState(() => _filter = filter),
          )).toList(),
        ),
        const SizedBox(height: 8),
        for (final alert in visible)
          _AlertTile(
            alert: alert,
            acknowledged: _acknowledged.contains(alert.id),
            onAcknowledge: () => setState(() => _acknowledged.add(alert.id)),
          ),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: Text('No alerts in this view')),
          ),
      ],
    );
  }
}

class _SensorsPage extends StatelessWidget {
  const _SensorsPage();

  @override
  Widget build(BuildContext context) => _SectionPage(
    title: 'Sensor health',
    eyebrow: 'Hold equipment',
    children: [
      const _PreviewNotice('Hardware is not connected · health and calibration are not verified'),
      const SizedBox(height: 12),
      const _SensorTile(name: 'Temperature probe', model: 'DS18B20', icon: Icons.thermostat_rounded),
      const _SensorTile(name: 'Humidity sensor', model: 'DHT22', icon: Icons.water_drop_outlined),
      const _SensorTile(name: 'Gas sensor', model: 'MQ-7 / MQ-135', icon: Icons.air_rounded),
      const _SensorTile(name: 'Storage lid switch', model: 'Magnetic reed switch', icon: Icons.sensor_door_outlined),
    ],
  );
}

class _OfflineQueuePage extends StatelessWidget {
  const _OfflineQueuePage();

  @override
  Widget build(BuildContext context) => _SectionPage(
    title: 'Offline queue',
    eyebrow: 'Local-first workflow',
    children: [
      const _PreviewNotice('Queue preview only · records are not persisted or synced yet'),
      const SizedBox(height: 14),
      const _QueueTile(title: 'Temperature sample', detail: 'Waiting for local storage · 10:42 AM'),
      const _QueueTile(title: 'Lid state change', detail: 'Waiting for local storage · 09:18 AM'),
      const _QueueTile(title: 'Humidity sample', detail: 'Waiting for local storage · Yesterday'),
      const SizedBox(height: 8),
      const Text(
        'Offline persistence and sync require the storage database and hardware data source to be connected.',
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
      ),
    ],
  );
}

class _BatchesPage extends StatefulWidget {
  const _BatchesPage();

  @override
  State<_BatchesPage> createState() => _BatchesPageState();
}

class _BatchesPageState extends State<_BatchesPage> {
  final List<_FishBatch> _batches = [
    _FishBatch('Yellowfin tuna', 18, DateTime(2026, 12, 24, 5, 30)),
    _FishBatch('Skipjack tuna', 12.5, DateTime(2026, 12, 24, 8, 15)),
  ];

  Future<void> _addBatch() async {
    final batch = await showDialog<_FishBatch>(
      context: context,
      builder: (_) => const _AddBatchDialog(),
    );
    if (batch == null || !mounted) return;
    setState(() => _batches.insert(0, batch));
  }

  @override
  Widget build(BuildContext context) => _SectionPage(
    title: 'Fish batches',
    eyebrow: 'Catch inventory',
    children: [
      const _PreviewNotice('Demo batches · saved for this screen session only'),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _addBatch,
        icon: const Icon(Icons.add),
        label: const Text('Add batch'),
      ),
      const SizedBox(height: 12),
      for (final batch in _batches) _BatchTile(batch: batch),
    ],
  );
}

class _AddBatchDialog extends StatefulWidget {
  const _AddBatchDialog();

  @override
  State<_AddBatchDialog> createState() => _AddBatchDialogState();
}

class _AddBatchDialogState extends State<_AddBatchDialog> {
  final _speciesController = TextEditingController();
  final _weightController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _speciesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _save() {
    final species = _speciesController.text.trim();
    final weight = double.tryParse(_weightController.text.trim());
    if (species.isEmpty || weight == null || !weight.isFinite || weight <= 0) {
      setState(() => _error = 'Enter a fish type and a weight above zero.');
      return;
    }
    Navigator.pop(context, _FishBatch(species, weight, DateTime.now()));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add fish batch'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const ValueKey('batch-species'),
          controller: _speciesController,
          decoration: const InputDecoration(labelText: 'Fish type'),
        ),
        TextField(
          key: const ValueKey('batch-weight'),
          controller: _weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Weight (kg)'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: AppTheme.statusDanger)),
        ],
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _save, child: const Text('Save batch')),
    ],
  );
}

class _ShelfLifePage extends StatelessWidget {
  const _ShelfLifePage();

  @override
  Widget build(BuildContext context) => _SectionPage(
    title: 'Shelf-life planner',
    eyebrow: 'Freshness planning',
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.statusWarningLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.statusWarning.withValues(alpha: 0.35)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.hourglass_disabled_rounded, color: AppTheme.statusWarning),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimate unavailable', style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('No validated model or connected sensor history is available for a safe shelf-life estimate.'),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const Text('What the planner needs', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      const _RequirementTile(number: '01', text: 'Fish species and catch time for each batch'),
      const _RequirementTile(number: '02', text: 'Continuous, timestamped hold temperature history'),
      const _RequirementTile(number: '03', text: 'A validated freshness model reviewed for the target species'),
      const SizedBox(height: 12),
      const Text(
        'Always follow local food-safety guidance and inspect the catch; an app estimate cannot certify that fish is safe to eat.',
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
      ),
    ],
  );
}

class _Surface extends StatelessWidget {
  final Widget child;

  const _Surface({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppTheme.cardBorder),
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetricTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => _Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class _StorageAlert {
  final String id;
  final String title;
  final String detail;
  final bool isWarning;

  const _StorageAlert(this.id, this.title, this.detail, this.isWarning);
}

class _AlertTile extends StatelessWidget {
  final _StorageAlert alert;
  final bool acknowledged;
  final VoidCallback onAcknowledge;

  const _AlertTile({
    required this.alert,
    required this.acknowledged,
    required this.onAcknowledge,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _Surface(
      child: Row(
        children: [
          Icon(
            alert.isWarning ? Icons.warning_amber_rounded : Icons.info_outline,
            color: alert.isWarning ? AppTheme.statusWarning : AppTheme.primaryBlue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(alert.detail, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          if (acknowledged)
            const Icon(Icons.check_circle_outline, color: AppTheme.statusGreen)
          else
            IconButton(
              key: ValueKey('acknowledge-${alert.id}'),
              tooltip: 'Acknowledge alert',
              onPressed: onAcknowledge,
              icon: const Icon(Icons.done),
            ),
        ],
      ),
    ),
  );
}

class _SensorTile extends StatelessWidget {
  final String name;
  final String model;
  final IconData icon;

  const _SensorTile({required this.name, required this.model, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _Surface(
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(model, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const Text('Not connected', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    ),
  );
}

class _QueueTile extends StatelessWidget {
  final String title;
  final String detail;

  const _QueueTile({required this.title, required this.detail});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _Surface(
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(detail, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const Text('Preview', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    ),
  );
}

class _FishBatch {
  final String species;
  final double weightKg;
  final DateTime caughtAt;

  const _FishBatch(this.species, this.weightKg, this.caughtAt);
}

class _BatchTile extends StatelessWidget {
  final _FishBatch batch;

  const _BatchTile({required this.batch});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _Surface(
      child: Row(
        children: [
          const Icon(Icons.set_meal_rounded, color: AppTheme.primaryBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(batch.species, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('Caught ${MaterialLocalizations.of(context).formatMediumDate(batch.caughtAt)}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Text('${batch.weightKg.toStringAsFixed(1)} kg', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class _RequirementTile extends StatelessWidget {
  final String number;
  final String text;

  const _RequirementTile({required this.number, required this.text});

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      radius: 16,
      backgroundColor: const Color(0xFFEAF3FB),
      child: Text(number, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
    ),
    title: Text(text, style: const TextStyle(fontSize: 12, height: 1.35)),
  );
}