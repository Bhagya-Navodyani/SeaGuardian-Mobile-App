import 'package:flutter/material.dart';

import '../../models/boat_model.dart';
import '../../theme/app_theme.dart';
import 'communication_controller.dart';
import 'communication_widgets.dart';

/// One chat view for both saved vessels and explicitly labelled demo history.
class ChatScreen extends StatefulWidget {
  final BoatInfo selectedBoat;
  final CommunicationController controller;

  const ChatScreen({
    super.key,
    required this.selectedBoat,
    required this.controller,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _sendMessage({String? text}) {
    final saved = widget.controller.saveLocalMessage(
      widget.selectedBoat,
      text ?? _messageController.text,
    );
    if (saved == null) return;
    _messageController.clear();
    _inputFocus.requestFocus();
    _scrollToBottom();
  }

  void _gpsAction() {
    final coordinates = widget.controller.coordinates;
    if (coordinates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS unavailable. No location source is connected.'),
        ),
      );
      return;
    }
    _sendMessage(text: 'Location: ${coordinates.label}');
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final boat = widget.selectedBoat;
      final messages = boat.messages;
      final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
      // Re-run after the keyboard changes the history viewport.
      _scrollToBottom();
      return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.directions_boat_rounded,
                  color: AppTheme.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      boat.vesselName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      boat.id,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            if (boat.isDemo)
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Center(child: StatusPill(label: 'Demo')),
              ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    color: AppTheme.surfaceWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusPill(
                          label: boat.reachabilityLabel,
                          color: reachabilityColor(boat),
                        ),
                        StatusPill(
                          label:
                              'Local BLE: ${widget.controller.bridge.label.toLowerCase()}',
                          icon: Icons.bluetooth,
                          color: widget.controller.bridge.isConnected
                              ? AppTheme.statusGreen
                              : AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  if (!keyboardOpen)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: CommunicationNotice(
                        text: 'Messages are saved locally and queued until the bridge and firmware protocol are ready.',
                      ),
                    ),
                  Expanded(
                    child: messages.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No messages yet.\nWrite a message to queue it offline.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          )
                        : ListView.builder(
                            key: const ValueKey('conversation-history'),
                            controller: _scrollController,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final previous = index > 0
                                  ? messages[index - 1].createdAt
                                  : null;
                              final newDay =
                                  previous == null ||
                                  !DateUtils.isSameDay(
                                    previous.toLocal(),
                                    message.createdAt.toLocal(),
                                  );
                              return Column(
                                children: [
                                  if (newDay)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 14,
                                        top: 4,
                                      ),
                                      child: StatusPill(
                                        label: MaterialLocalizations.of(context)
                                            .formatMediumDate(
                                              message.createdAt.toLocal(),
                                            ),
                                      ),
                                    ),
                                  _MessageBubble(
                                    message: message,
                                    onRetry:
                                        (message.delivery ==
                                                MessageDelivery.failed ||
                                            message.delivery ==
                                                MessageDelivery
                                                    .acceptedByLocalEsp32 ||
                                            message.delivery ==
                                                MessageDelivery
                                                    .receivedByRemoteEsp32)
                                        ? () => widget.controller.retryMessage(
                                            message.id,
                                          )
                                        : null,
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      border: Border(
                        top: BorderSide(color: AppTheme.cardBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!keyboardOpen)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => _sendMessage(
                                text: 'Requesting harbour entry information.',
                              ),
                              icon: const Icon(Icons.anchor_rounded, size: 15),
                              label: const Text(
                                'Harbour request',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: TextField(
                                key: const ValueKey('message-input'),
                                controller: _messageController,
                                focusNode: _inputFocus,
                                minLines: 1,
                                maxLines: 4,
                                maxLength: 1000,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _sendMessage(),
                                onTap: _scrollToBottom,
                                decoration: InputDecoration(
                                  hintText: 'Type a message…',
                                  counterText: 'Maximum 96 UTF-8 bytes',
                                  filled: true,
                                  fillColor: AppTheme.backgroundLight,
                                  contentPadding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    4,
                                    12,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: 'Share available GPS',
                                    onPressed: _gpsAction,
                                    icon: const Icon(
                                      Icons.location_on_outlined,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(26),
                                    borderSide: const BorderSide(
                                      color: AppTheme.cardBorder,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(26),
                                    borderSide: const BorderSide(
                                      color: AppTheme.cardBorder,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              width: 48,
                              child: IconButton.filled(
                                key: const ValueKey('send-message'),
                                tooltip: 'Queue message',
                                style: IconButton.styleFrom(
                                  backgroundColor: AppTheme.primaryBlue,
                                ),
                                onPressed: () => _sendMessage(),
                                icon: const Icon(Icons.send_rounded),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'BLE writes do not confirm recipient delivery',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  final VoidCallback? onRetry;
  const _MessageBubble({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final emergency = message.emergency;
    final outgoing = message.isMe && emergency == null;
    final foreground = outgoing ? Colors.white : AppTheme.textPrimary;
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width.clamp(0, 720) * 0.86,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: emergency != null
              ? AppTheme.statusDangerLight
              : outgoing
              ? AppTheme.primaryBlue
              : AppTheme.surfaceWhite,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isMe ? 16 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 16),
          ),
          border: Border.all(
            color: emergency != null
                ? AppTheme.statusDanger.withValues(alpha: 0.4)
                : outgoing
                ? Colors.transparent
                : AppTheme.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emergency != null) ...[
              Text.rich(
                const TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.sos_rounded,
                        size: 21,
                        color: AppTheme.statusDanger,
                      ),
                    ),
                    TextSpan(text: '  EMERGENCY ALERT'),
                  ],
                ),
                style: const TextStyle(
                  color: AppTheme.statusDanger,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              message.text,
              style: TextStyle(fontSize: 14, color: foreground, height: 1.4),
            ),
            if (emergency != null) ...[
              const SizedBox(height: 10),
              Text(
                'From: ${emergency.senderBoatId}\nGPS: ${emergency.coordinates?.label ?? 'Unavailable'}',
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              SelectableText(
                'ID: ${message.id}',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${emergency.confirmedCount} individual acknowledgements confirmed',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
              for (final entry in emergency.vesselAcknowledgements.entries)
                Text(
                  '${entry.key}: ${entry.value == null ? 'Unconfirmed' : communicationTime(context, entry.value!)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              if (!message.isMe)
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: null,
                    icon: Icon(Icons.reply_rounded, size: 16),
                    label: Text(
                      'Acknowledge · not configured',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              runSpacing: 3,
              children: [
                Text(
                  communicationTime(context, message.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: outgoing ? Colors.white70 : AppTheme.textSecondary,
                  ),
                ),
                Text(
                  message.statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: outgoing ? Colors.white70 : AppTheme.textSecondary,
                  ),
                ),
                if (message.route != null)
                  Text(
                    message.route!,
                    style: TextStyle(
                      fontSize: 10,
                      color: outgoing ? Colors.white70 : AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
            if (message.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  message.error!,
                  style: TextStyle(fontSize: 10, color: foreground),
                ),
              ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: foreground),
                child: const Text('Retry'),
              ),
            if (message.isDemo && emergency != null)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Demo alert · no live emergency received',
                  style: TextStyle(fontSize: 10, color: AppTheme.statusDanger),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
