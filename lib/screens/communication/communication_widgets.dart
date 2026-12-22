import 'package:flutter/material.dart';

import '../../models/boat_model.dart';
import '../../theme/app_theme.dart';

class CommunicationCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const CommunicationCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: padding, child: child),
  );
}

class CommunicationBody extends StatelessWidget {
  final List<Widget> children;

  const CommunicationBody({super.key, required this.children});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    ),
  );
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    this.color = AppTheme.textSecondary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          if (icon != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(icon, size: 13, color: color),
              ),
            ),
          TextSpan(text: label),
        ],
      ),
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
    ),
  );
}

class CommunicationNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;

  const CommunicationNotice({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color = AppTheme.textSecondary,
  });

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontSize: 12, color: color, height: 1.4),
        ),
      ),
    ],
  );
}

String communicationTime(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

String communicationTimestamp(BuildContext context, DateTime time) =>
    '${MaterialLocalizations.of(context).formatMediumDate(time.toLocal())} · '
    '${communicationTime(context, time)}';

Color reachabilityColor(BoatInfo boat) => switch (boat.reachability) {
  VesselReachability.reachable when !boat.isDemo => AppTheme.statusGreen,
  VesselReachability.unreachable => AppTheme.statusWarning,
  _ => AppTheme.textSecondary,
};
