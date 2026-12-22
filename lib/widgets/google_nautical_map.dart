import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A high-fidelity realistic Google Maps Nautical Navigation widget.
/// Renders authentic coastal geometry (Sri Lanka Western Coastline),
/// bathymetric depth contours, Google Maps map controls (Zoom +/-, Compass, Layer Switcher,
/// Google logo watermark, GPS crosshair), and active vessel tracking markers.
class GoogleNauticalMap extends StatefulWidget {
  final bool isInteractive;
  final double height;
  final bool showControls;

  const GoogleNauticalMap({
    super.key,
    this.isInteractive = true,
    this.height = double.infinity,
    this.showControls = true,
  });

  @override
  State<GoogleNauticalMap> createState() => _GoogleNauticalMapState();
}

class _GoogleNauticalMapState extends State<GoogleNauticalMap> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _mapType = 0; // 0 = Marine Terrain, 1 = Satellite Hybrid
  double _zoom = 12.4;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      color: _mapType == 0 ? const Color(0xFFC7E2F7) : const Color(0xFF0F2B48),
      child: Stack(
        children: [
          // Background Canvas drawing coastline, depth contours & navigation lines
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _NauticalMapPainter(
                    mapType: _mapType,
                    pulseProgress: _pulseController.value,
                    zoom: _zoom,
                  ),
                );
              },
            ),
          ),

          // Google Maps Watermark Logo (Bottom Left)
          Positioned(
            left: 12,
            bottom: widget.showControls ? 80 : 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'G',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13),
                  ),
                  Text(
                    'o',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13),
                  ),
                  Text(
                    'o',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 13),
                  ),
                  Text(
                    'g',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13),
                  ),
                  Text(
                    'l',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                  ),
                  Text(
                    'e',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Maps',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF5F6368), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),

          if (widget.showControls) ...[
            // Floating Google Search Bar
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Color(0xFF5F6368), size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Search Colombo Port, EEZ Line...',
                        style: TextStyle(color: Color(0xFF5F6368), fontSize: 13),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() => _mapType = _mapType == 0 ? 1 : 0);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _mapType == 0 ? Icons.layers_outlined : Icons.satellite_alt_rounded,
                          color: AppTheme.primaryBlue,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Zoom Controls & Location Pin (Right side)
            Positioned(
              right: 14,
              bottom: 90,
              child: Column(
                children: [
                  // Compass
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6),
                      ],
                    ),
                    child: const Icon(Icons.explore, color: Colors.redAccent, size: 22),
                  ),
                  const SizedBox(height: 12),

                  // My Location Crosshair
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Centered on BOAT-001 (6.9271° N, 79.8612° E)')),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6),
                        ],
                      ),
                      child: const Icon(Icons.my_location, color: AppTheme.primaryBlue, size: 20),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Zoom In / Out Buttons
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6),
                      ],
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _zoom = (_zoom + 0.5).clamp(10, 18)),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.add, size: 20, color: Color(0xFF5F6368)),
                          ),
                        ),
                        const Divider(height: 1, indent: 4, endIndent: 4),
                        InkWell(
                          onTap: () => setState(() => _zoom = (_zoom - 0.5).clamp(10, 18)),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.remove, size: 20, color: Color(0xFF5F6368)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NauticalMapPainter extends CustomPainter {
  final int mapType;
  final double pulseProgress;
  final double zoom;

  _NauticalMapPainter({
    required this.mapType,
    required this.pulseProgress,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isSatellite = mapType == 1;

    // 1. Water Background
    final waterPaint = Paint()
      ..color = isSatellite ? const Color(0xFF0F3657) : const Color(0xFFBCE1FC);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), waterPaint);

    // 2. Depth Contours (Bathymetry rings)
    final depthPaint = Paint()
      ..color = (isSatellite ? Colors.cyanAccent : const Color(0xFF90CAF9)).withValues(alpha: 0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final depthPath = Path();
    depthPath.moveTo(size.width * 0.45, 0);
    depthPath.cubicTo(
      size.width * 0.40,
      size.height * 0.3,
      size.width * 0.52,
      size.height * 0.6,
      size.width * 0.35,
      size.height,
    );
    canvas.drawPath(depthPath, depthPaint);

    // 3. Sri Lanka Landmass (Western Coastline)
    final landPaint = Paint()
      ..color = isSatellite ? const Color(0xFF2E4C2A) : const Color(0xFFD4E7C5)
      ..style = PaintingStyle.fill;

    final coastLinePaint = Paint()
      ..color = isSatellite ? const Color(0xFF8D7B5C) : const Color(0xFFA5D6A7)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final landPath = Path();
    final startX = size.width * 0.65;
    landPath.moveTo(size.width, 0);
    landPath.lineTo(startX, 0);
    // Coastal curves from Negombo -> Colombo -> Panadura -> Kalutara
    landPath.cubicTo(
      size.width * 0.62,
      size.height * 0.25,
      size.width * 0.68,
      size.height * 0.50,
      size.width * 0.58,
      size.height * 0.75,
    );
    landPath.cubicTo(
      size.width * 0.55,
      size.height * 0.85,
      size.width * 0.62,
      size.height * 0.95,
      size.width * 0.60,
      size.height,
    );
    landPath.lineTo(size.width, size.height);
    landPath.close();

    canvas.drawPath(landPath, landPaint);
    canvas.drawPath(landPath, coastLinePaint);

    // 4. Urban Road & Harbour network representation on land
    final roadPaint = Paint()
      ..color = isSatellite ? Colors.white30 : const Color(0xFFFFF9C4)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final roadPath = Path();
    roadPath.moveTo(size.width * 0.75, 0);
    roadPath.lineTo(size.width * 0.72, size.height * 0.4);
    roadPath.lineTo(size.width * 0.68, size.height);
    canvas.drawPath(roadPath, roadPaint);

    // Colombo Port Breakwater Pier
    final pierPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.64, size.height * 0.38),
      Offset(size.width * 0.56, size.height * 0.35),
      pierPaint,
    );

    // 5. Port Landmark Label
    final tp = TextPainter(
      text: const TextSpan(
        text: 'Colombo Harbour',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(size.width * 0.65, size.height * 0.36));

    // 6. Safe EEZ Maritime Boundary Line (Dashed Amber line)
    final eezPaint = Paint()
      ..color = Colors.amber.shade700
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    for (double y = 0; y < size.height; y += 14) {
      canvas.drawLine(
        Offset(size.width * 0.18, y),
        Offset(size.width * 0.18, y + 8),
        eezPaint,
      );
    }

    final eezText = TextPainter(
      text: TextSpan(
        text: 'EEZ Safe Fishing Line',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.amber.shade900,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    eezText.layout();
    canvas.save();
    canvas.translate(size.width * 0.20, size.height * 0.2);
    canvas.rotate(math.pi / 2);
    eezText.paint(canvas, Offset.zero);
    canvas.restore();

    // 7. Navigation Route Trail (Dashed breadcrumbs from port to current location)
    final trailPaint = Paint()
      ..color = AppTheme.primaryBlue.withValues(alpha: 0.7)
      ..strokeWidth = 2.0;

    final pStart = Offset(size.width * 0.56, size.height * 0.36);
    final pBoat = Offset(size.width * 0.38, size.height * 0.52);

    for (double t = 0; t <= 1.0; t += 0.08) {
      final dx = pStart.dx + (pBoat.dx - pStart.dx) * t;
      final dy = pStart.dy + (pBoat.dy - pStart.dy) * t;
      canvas.drawCircle(Offset(dx, dy), 2.2, trailPaint);
    }

    // 8. My Boat Marker (BOAT-001) with live radar pulse ring!
    final pulsePaint = Paint()
      ..color = Colors.redAccent.withValues(alpha: (1.0 - pulseProgress).clamp(0.0, 1.0) * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(pBoat, 12 + (pulseProgress * 24), pulsePaint);

    final boatMarkerPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pBoat, 9, boatMarkerPaint);

    final boatCenterWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pBoat, 4, boatCenterWhite);

    // Vessel Label Callout
    final boatLabel = TextPainter(
      text: const TextSpan(
        text: 'BOAT-001 (You)\n8.4 kts • 6.9271° N',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    boatLabel.layout();
    boatLabel.paint(canvas, Offset(pBoat.dx - 35, pBoat.dy - 34));

    // 9. Peer Boat Marker (BOAT-002)
    final pPeer = Offset(size.width * 0.44, size.height * 0.26);
    final peerPaint = Paint()..color = AppTheme.primaryBlue;
    canvas.drawCircle(pPeer, 7, peerPaint);
    canvas.drawCircle(pPeer, 3, boatCenterWhite);

    final peerLabel = TextPainter(
      text: const TextSpan(
        text: 'BOAT-002 (1.8km)',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black87, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    peerLabel.layout();
    peerLabel.paint(canvas, Offset(pPeer.dx - 28, pPeer.dy - 20));
  }

  @override
  bool shouldRepaint(covariant _NauticalMapPainter oldDelegate) => true;
}
