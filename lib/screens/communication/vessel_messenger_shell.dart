import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/boat_model.dart';
import '../../theme/app_theme.dart';
import 'communication_controller.dart';
import 'communication_widgets.dart';

/// Reuses the former Connect tab as a direct route; there is no nested shell.
/// Optional actions are integration points, never simulated hardware operations.
class ConnectDeviceScreen extends StatelessWidget {
  final CommunicationController controller;
  final VoidCallback? onScanRequested;
  final ValueChanged<SeaGuardianDevice>? onConnectRequested;
  final VoidCallback? onDisconnectRequested;

  const ConnectDeviceScreen({
    super.key,
    required this.controller,
    this.onScanRequested,
    this.onConnectRequested,
    this.onDisconnectRequested,
  });

  Future<void> _perform(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bluetooth action failed: $error')),
      );
    }
  }

  void _scan(BuildContext context) {
    if (onScanRequested != null) {
      onScanRequested!();
      return;
    }
    _perform(context, controller.scanDevices);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final status = controller.bridge;
      final devices = controller.devices;
      final busy = {
        BridgePhase.connecting,
        BridgePhase.discoveringServices,
        BridgePhase.reconnecting,
      }.contains(status.phase);
      final statusColor = switch (status.phase) {
        BridgePhase.connected => AppTheme.statusGreen,
        BridgePhase.error => AppTheme.statusDanger,
        BridgePhase.permissionRequired => AppTheme.statusWarning,
        _ => AppTheme.textSecondary,
      };
      return Scaffold(
        appBar: AppBar(title: const Text('Connect Device')),
        body: CommunicationBody(
          children: [
            CommunicationCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bluetooth, color: AppTheme.primaryBlue),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Bluetooth adapter',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatusPill(label: controller.adapterLabel),
                  const SizedBox(height: 10),
                  const Text(
                    'Android requires Nearby devices permission. Android 7–11 additionally requires foreground location for BLE scanning.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CommunicationCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LOCAL BOAT · THIS PHONE',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    controller.identity.boatId ?? 'Boat ID unassigned',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StatusPill(
                    label: status.label,
                    color: statusColor,
                    icon: Icons.bluetooth,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    status.deviceName ?? 'No local ESP32-S3 linked',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    status.detail ??
                        'Select the ESP32-S3 installed on your own boat. '
                            'Other vessels are reached through ESP-NOW / LoRa.',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (status.isConnected || busy) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.statusDanger,
                      ),
                      onPressed:
                          onDisconnectRequested ??
                          () => _perform(context, controller.disconnectDevice),
                      icon: const Icon(Icons.bluetooth_disabled),
                      label: const Text('Disconnect'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (status.phase == BridgePhase.permissionRequired)
              OutlinedButton.icon(
                onPressed: () =>
                    _perform(context, controller.requestPermissions),
                icon: const Icon(Icons.security),
                label: const Text('Allow Bluetooth permissions'),
              ),
            if (status.phase == BridgePhase.permanentlyDenied)
              OutlinedButton.icon(
                onPressed: () =>
                    _perform(context, controller.openPermissionSettings),
                icon: const Icon(Icons.settings),
                label: const Text('Open app permission settings'),
              ),
            if (status.phase == BridgePhase.error ||
                status.phase == BridgePhase.disconnected ||
                status.phase == BridgePhase.bluetoothDisabled ||
                status.phase == BridgePhase.locationServicesDisabled)
              OutlinedButton.icon(
                onPressed: () => _perform(context, controller.retryConnection),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            FilledButton.icon(
              key: const ValueKey('scan-devices'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: AppTheme.primaryBlue,
              ),
              onPressed: busy || status.isConnected
                  ? null
                  : status.phase == BridgePhase.scanning
                  ? () => _perform(context, controller.cancelScan)
                  : () => _scan(context),
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(
                status.phase == BridgePhase.scanning
                    ? 'Stop scan'
                    : 'Scan for Devices',
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Available SeaGuardian Devices',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (devices.isEmpty)
              const CommunicationCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.bluetooth_searching,
                      color: AppTheme.textMuted,
                      size: 34,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No scan results',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Scan for your local ESP32-S3. Web previews do not provide real BLE scanning.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            for (final device in devices)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CommunicationCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        device.boatId ?? 'Boat ID unavailable',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (device.isDemo) const StatusPill(label: 'Demo'),
                          Text(
                            device.rssi == null
                                ? 'Signal unavailable'
                                : '${device.rssi} dBm',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          OutlinedButton(
                            onPressed:
                                device.isDemo || busy || status.isConnected
                                ? null
                                : () {
                                    if (onConnectRequested != null) {
                                      onConnectRequested!(device);
                                    } else {
                                      _perform(
                                        context,
                                        () => controller.connectDevice(device),
                                      );
                                    }
                                  },
                            child: const Text('Connect'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (controller.services.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '${controller.services.length} GATT services discovered',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            if (status.isConnected && !controller.messagingReady)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: CommunicationNotice(
                  text: 'Messaging awaits configured firmware UUIDs, identity and protocol. No messages are reported delivered.',
                ),
              ),
            const SizedBox(height: 16),
            const CommunicationNotice(
              text: 'Connect to your local bridge. Device names are discovery hints and do not verify identity.',
            ),
          ],
        ),
      );
    },
  );
}

/// The former radio identity tab, presented without an extra navigation layer.
class BoatIdentityScreen extends StatelessWidget {
  final CommunicationController controller;

  const BoatIdentityScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final identity = controller.identity;
      return Scaffold(
        appBar: AppBar(title: const Text('Boat Identity')),
        body: CommunicationBody(
          children: [
            CommunicationCard(
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 48,
                    height: 48,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.directions_boat_rounded,
                      size: 42,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          identity.boatId ?? 'Unassigned vessel',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Local vessel & hardware',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusPill(
                          label: controller.bridge.label,
                          color: controller.bridge.isConnected
                              ? AppTheme.statusGreen
                              : AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _IdentityField(
              icon: Icons.badge_outlined,
              title: 'Friendly Boat ID',
              value: identity.boatId,
              emptyValue: 'Unassigned',
              description: 'Your local vessel identifier, supplied by the onboard controller.',
            ),
            _IdentityField(
              icon: Icons.memory_rounded,
              title: 'Hardware UID',
              value: identity.hardwareUid,
              description: 'Permanent identity of your local ESP32-S3.',
            ),
            _IdentityField(
              icon: Icons.wifi_tethering_rounded,
              title: 'ESP-NOW MAC address',
              value: identity.espNowMac,
              description: 'Radio address used by the onboard ESP-NOW system.',
            ),
            _IdentityField(
              icon: Icons.bluetooth,
              title: 'BLE advertising name',
              value: identity.advertisingName,
              description: 'Name advertised by your local bridge.',
            ),
            _IdentityField(
              icon: Icons.system_update_alt_rounded,
              title: 'Firmware version',
              value: identity.firmwareVersion,
              description: 'Reported by the connected ESP32-S3.',
            ),
            _IdentityField(
              icon: Icons.code,
              title: 'Protocol version',
              value: identity.protocolVersion,
              description: 'Reported by the connected ESP32-S3.',
            ),
            _IdentityField(
              icon: Icons.checklist,
              title: 'Supported capabilities',
              value: identity.capabilities.isEmpty
                  ? null
                  : identity.capabilities.join(', '),
              description: 'Capabilities reported by firmware.',
            ),
            const CommunicationNotice(
              text: 'Identity is provided by the local hardware after the HELLO handshake. Advertising names do not prove device identity.',
            ),
          ],
        ),
      );
    },
  );
}

class _IdentityField extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final String emptyValue;
  final String description;

  const _IdentityField({
    required this.icon,
    required this.title,
    required this.value,
    required this.description,
    this.emptyValue = 'Unavailable',
  });

  Future<void> _copy(BuildContext context) async {
    if (value == null || value!.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value!));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$title copied')));
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CommunicationCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryBlue, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    hasValue ? value! : emptyValue,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: hasValue
                          ? AppTheme.primaryDark
                          : AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (hasValue)
                    TextButton.icon(
                      onPressed: () => _copy(context),
                      icon: const Icon(Icons.copy_outlined, size: 15),
                      label: const Text('Copy', style: TextStyle(fontSize: 12)),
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
