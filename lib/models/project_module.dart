import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Defines the 4 core IoT maritime telemetry modules for SeaGuardian.
class ProjectModule {
  final int moduleIndex;
  final String title;
  final String subtitle;
  final String categoryTag;
  final String statusText;
  final Color statusColor;
  final IconData icon;
  final Color themeColor;
  final Color gradientStart;
  final Color gradientEnd;
  final String imageAsset;
  final String hardwareUsed;
  final String description;

  const ProjectModule({
    required this.moduleIndex,
    required this.title,
    required this.subtitle,
    required this.categoryTag,
    required this.statusText,
    required this.statusColor,
    required this.icon,
    required this.themeColor,
    required this.gradientStart,
    required this.gradientEnd,
    required this.imageAsset,
    required this.hardwareUsed,
    required this.description,
  });

  static List<ProjectModule> get allModules => const [
        ProjectModule(
          moduleIndex: 1,
          title: 'Boat Safety',
          subtitle: 'Stability & Bilge Leakage',
          categoryTag: 'Hull & Navigation',
          statusText: 'Normal',
          statusColor: AppTheme.statusGreen,
          icon: Icons.health_and_safety_rounded,
          themeColor: Color(0xFF0284C7), // Ocean Sky Blue
          gradientStart: Color(0xFFF0F9FF),
          gradientEnd: Color(0xFFE0F2FE),
          imageAsset: 'assets/images/module_boat_safety.jpg',
          hardwareUsed: 'GPS Neo-6M, MPU-6050 Gyro/Tilt, Bilge Water Float Sensors',
          description:
              'Monitors vessel stability, heel/tilt angle, hull water leakage in the bilge, and manages hardware SOS emergency beacon triggers.',
        ),
        ProjectModule(
          moduleIndex: 2,
          title: 'Communication',
          subtitle: 'LoRa Mesh & Vessel Chat',
          categoryTag: 'Wireless Network',
          statusText: 'Strong',
          statusColor: AppTheme.statusGreen,
          icon: Icons.cell_tower_rounded,
          themeColor: Color(0xFF6366F1), // Royal Indigo
          gradientStart: Color(0xFFEEF2FF),
          gradientEnd: Color(0xFFE0E7FF),
          imageAsset: 'assets/images/module_communication.jpg',
          hardwareUsed: 'SX1278 LoRa 433MHz, ESP32 ESP-NOW (2.4GHz), BLE GATT Client',
          description:
              'Off-grid peer-to-peer maritime communication without cellular coverage. Handles long-range LoRa packet broadcasts, short-range ESP-NOW boat-to-boat chat, and emergency coordinate relays.',
        ),
        ProjectModule(
          moduleIndex: 3,
          title: 'Fish Storage',
          subtitle: 'Cold Chain Quality & Freshness',
          categoryTag: 'Cargo Hold',
          statusText: 'Good',
          statusColor: AppTheme.statusGreen,
          icon: Icons.set_meal_rounded,
          themeColor: Color(0xFF0D9488), // Deep Sea Teal
          gradientStart: Color(0xFFF0FDFA),
          gradientEnd: Color(0xFFCCFBF1),
          imageAsset: 'assets/images/module_fish_storage.jpg',
          hardwareUsed: 'DS18B20 Temp Probe, DHT22 Humidity, MQ-7 / MQ-135 Gas Sensors, Reed Switch Lid Sensor',
          description:
              'Monitors cold storage hold condition, CO/ammonia gas release, cold box opening count, and calculates estimated remaining fish shelf life.',
        ),
        ProjectModule(
          moduleIndex: 4,
          title: 'Boat Health',
          subtitle: 'Engine Telemetry & Hazards',
          categoryTag: 'Mechanical & Fire',
          statusText: 'Warning',
          statusColor: AppTheme.statusWarning,
          icon: Icons.engineering_rounded,
          themeColor: Color(0xFFEA580C), // Vivid Engine Amber/Orange
          gradientStart: Color(0xFFFFF7ED),
          gradientEnd: Color(0xFFFFEDD5),
          imageAsset: 'assets/images/module_boat_health.jpg',
          hardwareUsed: 'MAX6675 Thermocouple, Optical Flame Sensor, MQ-2 Smoke Sensor, SW-420 Vibration Sensor',
          description:
              'Detects engine overheating, early bilge fire outbreaks, hazardous engine compartment smoke, and mechanical shaft imbalance.',
        ),
      ];
}
