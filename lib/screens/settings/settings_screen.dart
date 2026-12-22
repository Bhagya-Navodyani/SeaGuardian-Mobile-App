import 'package:flutter/material.dart';

/// Screen: Settings Screen (Empty placeholder page)
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: const SizedBox.expand(),
    );
  }
}
