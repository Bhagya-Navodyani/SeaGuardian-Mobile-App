import 'package:flutter/material.dart';

import 'communication/communication_scope.dart';
import 'screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

/// ============================================================================
/// Project Name : SeaGuardian - Smart Fisherman Safety & Maritime Monitoring System
/// Course / Degree : Final Year Group Capstone Project
/// Project Architecture : Modular 4-Subsystem IoT Telemetry & Mesh Network
///
/// Core Subsystems:
/// - Subsystem 1: Boat Safety (Hull Incline/Tilt, Bilge Water Leakage & SOS Distress)
/// - Subsystem 2: Communication & Off-Grid Chat (ESP-NOW 2.4GHz + SX1278 LoRa 433MHz Mesh)
/// - Subsystem 3: Fish Cold Storage (DS18B20 Temp, Humidity, Toxic Gas & Spoilage AI)
/// - Subsystem 4: Boat Health & Engine Diagnostics (Thermocouple Heat, Flame, Smoke, Vibration)
/// ============================================================================

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CommunicationScope(child: SeaGuardianApp()));
}

/// The root application widget.
/// Configured with a clean maritime design system and structured navigation.
class SeaGuardianApp extends StatelessWidget {
  const SeaGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SeaGuardian',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
