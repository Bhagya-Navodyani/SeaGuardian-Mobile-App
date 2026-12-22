import 'package:flutter/material.dart';

import '../../communication/communication_scope.dart';

import '../../models/boat_model.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';
import 'communication_controller.dart';
import 'communication_widgets.dart';
import 'vessel_messenger_shell.dart';

/// The single entry point for chats, the local bridge, identity and SOS.
class CommunicationScreen extends StatefulWidget {
  final CommunicationController? controller;
  final bool showEmergencyActions;

  const CommunicationScreen({
    super.key,
    this.controller,
    this.showEmergencyActions = false,
  });

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  late CommunicationController _controller;
  bool _hasController = false;
  bool _ownsController = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasController) return;
    final shared = widget.controller ?? CommunicationScope.maybeOf(context);
    _controller = shared ?? CommunicationController();
    _ownsController = shared == null;
    _hasController = true;
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _openChat(BoatInfo boat) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(selectedBoat: boat, controller: _controller),
      ),
    );
  }

  Future<void> _addBoat() async {
    final id = await showDialog<String>(
      context: context,
      builder: (_) => const _AddBoatDialog(),
    );
    if (!mounted || id == null) return;
    try {
      _openChat(_controller.findOrCreateBoat(id));
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
  }

  void _showInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SeaGuardian Communication'),
        content: const SingleChildScrollView(
          child: Text(
            'Your phone will connect to its own local ESP32-S3 over BLE. '
            'The onboard ESP-NOW / LoRa system will relay messages to other boats.\n\n'
            'Android BLE scanning and local GATT operations are available after permission. '
            'Messaging requires a compatible bridge and a successful identity handshake.\n\n'
            'Messages are saved locally and queued offline. A BLE write is not '
            'recipient delivery. Radio status remains unavailable until firmware reports it.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSos() async {
    final existing = _controller.preparedEmergency;
    final timestamp = existing?.createdAt ?? DateTime.now();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.sos_rounded,
          color: AppTheme.statusDanger,
          size: 32,
        ),
        title: Text(
          existing == null ? 'Confirm SOS broadcast' : 'Prepared SOS draft',
        ),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request assistance from all reachable compatible vessels.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            _SosDetail(
              'Sender Boat ID',
              _controller.identity.boatId ?? 'Unassigned',
            ),
            _SosDetail(
              'GPS coordinates',
              _controller.coordinates?.label ?? 'Unavailable',
            ),
            _SosDetail('Timestamp', communicationTimestamp(context, timestamp)),
            const _SosDetail('Method', 'ESP-NOW / LoRa · integration pending'),
            const SizedBox(height: 12),
            const CommunicationNotice(
              text:
                  'Emergency broadcasting is not connected. Confirm SOS only prepares a local draft. '
                  'No broadcast or vessel acknowledgement will occur.',
              icon: Icons.warning_amber_rounded,
              color: AppTheme.statusDanger,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.statusDanger,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm SOS'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _controller.prepareEmergency(timestamp: timestamp);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'SOS prepared locally. Not transmitted. No acknowledgements confirmed.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final boats = _controller.boats;
      final emergency = _controller.preparedEmergency;
      final demoAlertBoat = boats
          .where(
            (boat) => boat.messages.any(
              (message) => message.isDemo && message.isEmergency,
            ),
          )
          .firstOrNull;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Communication'),
          actions: [
            IconButton(
              tooltip: 'Communication information',
              onPressed: _showInfo,
              icon: const Icon(
                Icons.info_outline_rounded,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        body: CommunicationBody(
          children: [
            CommunicationCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryBlue.withValues(
                          alpha: 0.09,
                        ),
                        child: const Icon(
                          Icons.bluetooth_disabled,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Local Bluetooth',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _controller.bridge.label,
                              style: TextStyle(
                                color: _controller.bridge.isConnected
                                    ? AppTheme.statusGreen
                                    : AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Connect your own ESP32-S3. Remote boats communicate through the radio network.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        key: const ValueKey('connect-device'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ConnectDeviceScreen(controller: _controller),
                          ),
                        ),
                        icon: const Icon(Icons.bluetooth_searching, size: 18),
                        label: const Text('Connect Device'),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('boat-identity'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                BoatIdentityScreen(controller: _controller),
                          ),
                        ),
                        icon: const Icon(Icons.badge_outlined, size: 18),
                        label: const Text('Boat Identity'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _RadioCard(
                    title: 'ESP-NOW',
                    icon: Icons.wifi_tethering_rounded,
                    connected: _controller.telemetry.espNowConnected,
                    rssi: _controller.telemetry.espNowRssi,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _RadioCard(
                    title: 'LoRa',
                    icon: Icons.cell_tower_rounded,
                    connected: _controller.telemetry.loraConnected,
                    rssi: _controller.telemetry.loraRssi,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CommunicationCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Communication Quality',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        _controller.telemetry.quality == null
                            ? 'Unavailable'
                            : '${(_controller.telemetry.quality!.clamp(0, 1) * 100).round()}%',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _controller.telemetry.quality?.clamp(0.0, 1.0) ?? 0,
                    minHeight: 5,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    backgroundColor: AppTheme.cardBorder,
                  ),
                  SizedBox(height: 7),
                  Text(
                    _controller.telemetry.actualProtocol ??
                        'Waiting for hardware telemetry',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (widget.showEmergencyActions)
              FilledButton.icon(
                key: const ValueKey('sos-broadcast'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.statusDanger,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                onPressed: _confirmSos,
                icon: const Icon(Icons.sos_rounded, size: 24),
                label: const Text(
                  'SOS EMERGENCY BROADCAST',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            if (widget.showEmergencyActions && emergency != null) ...[
              const SizedBox(height: 10),
              CommunicationCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CommunicationNotice(
                      text: 'SOS prepared · Not transmitted',
                      icon: Icons.warning_amber_rounded,
                      color: AppTheme.statusDanger,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      emergency.id,
                      style: const TextStyle(fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      communicationTimestamp(context, emergency.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${emergency.emergency!.confirmedCount} vessel acknowledgements confirmed',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'No recipients or deliveries are assumed.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(
                  Icons.directions_boat_rounded,
                  color: AppTheme.primaryBlue,
                  size: 21,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Boats & Messages',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Add boat by ID',
                  onPressed: _addBoat,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            if (boats.any((boat) => boat.isDemo))
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'Demo conversations are examples. Reachability is not verified.',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ),
            CommunicationCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var index = 0; index < boats.length; index++) ...[
                    if (index > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    _BoatRow(
                      boat: boats[index],
                      onTap: () => _openChat(boats[index]),
                    ),
                  ],
                  if (boats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Add a boat to start a conversation.'),
                    ),
                ],
              ),
            ),
            if (widget.showEmergencyActions && demoAlertBoat != null) ...[
              const SizedBox(height: 10),
              CommunicationCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.statusDanger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Demo SOS · ${demoAlertBoat.vesselName}\nExample alert, not a live emergency.',
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.4,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openChat(demoAlertBoat),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Recent Transmissions',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            CommunicationCard(
              padding: const EdgeInsets.all(14),
              child: _controller.activity.isEmpty
                  ? const CommunicationNotice(
                      text: 'No transmissions recorded.',
                      icon: Icons.history_rounded,
                    )
                  : Column(
                      children: [
                        const CommunicationNotice(
                          text: 'Status advances only after genuine firmware acknowledgements.',
                        ),
                        for (final message in _controller.activity.take(3))
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  message.isEmergency
                                      ? Icons.sos_rounded
                                      : Icons.schedule,
                                  size: 19,
                                  color: message.isEmergency
                                      ? AppTheme.statusDanger
                                      : AppTheme.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${message.isEmergency ? 'SOS draft' : message.statusLabel}\n'
                                    '${communicationTime(context, message.createdAt)}${message.route == null ? '' : ' · ${message.route}'}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            CommunicationNotice(
              text: _controller.error ?? 'Messages are saved on this device. Delivery depends on firmware acknowledgements; radio telemetry is unavailable in V1.',
              color: _controller.error == null
                  ? AppTheme.primaryBlue
                  : AppTheme.statusWarning,
            ),
          ],
        ),
      );
    },
  );
}

class _RadioCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool? connected;
  final int? rssi;

  const _RadioCard({
    required this.title,
    required this.icon,
    this.connected,
    this.rssi,
  });

  @override
  Widget build(BuildContext context) => CommunicationCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 25),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          connected == null
              ? 'Status unknown'
              : connected!
              ? 'Connected'
              : 'Disconnected',
          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          rssi == null ? 'RSSI unavailable' : '$rssi dBm',
          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    ),
  );
}

class _BoatRow extends StatelessWidget {
  final BoatInfo boat;
  final VoidCallback onTap;

  const _BoatRow({required this.boat, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.09),
            child: const Icon(
              Icons.directions_boat_rounded,
              size: 22,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      boat.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    if (boat.isDemo) const StatusPill(label: 'Demo'),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  boat.vesselName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  boat.lastMessage,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  boat.reachabilityLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: reachabilityColor(boat),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Chat with ${boat.id}',
            key: ValueKey('chat-${boat.id}'),
            onPressed: onTap,
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SosDetail extends StatelessWidget {
  final String title;
  final String value;

  const _SosDetail(this.title, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13)),
      ],
    ),
  );
}

class _AddBoatDialog extends StatefulWidget {
  const _AddBoatDialog();

  @override
  State<_AddBoatDialog> createState() => _AddBoatDialogState();
}

class _AddBoatDialogState extends State<_AddBoatDialog> {
  final _text = TextEditingController();
  final _form = GlobalKey<FormState>();

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _text.text.trim());
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add boat'),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Save a conversation by vessel ID. This does not discover or connect to that vessel.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _text,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            maxLength: 32,
            decoration: const InputDecoration(
              labelText: 'Boat ID',
              hintText: 'e.g. BOAT-004',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a boat ID'
                : null,
            onFieldSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Open chat')),
    ],
  );
}
