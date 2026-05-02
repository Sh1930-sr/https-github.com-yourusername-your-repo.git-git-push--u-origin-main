import 'package:flutter/material.dart';
import '../../app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final String title;
  
  const SettingsScreen({super.key, required this.title});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = true;
  bool _faceId = false;
  bool _location = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassSurface(
            padding: 8,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications', style: TextStyle(color: Colors.white)),
                  activeColor: kGold,
                  value: _notifications,
                  onChanged: (val) => setState(() => _notifications = val),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.1)),
                SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(color: Colors.white)),
                  activeColor: kGold,
                  value: _darkMode,
                  onChanged: (val) => setState(() => _darkMode = val),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.1)),
                SwitchListTile(
                  title: const Text('Face ID / Biometric Login', style: TextStyle(color: Colors.white)),
                  activeColor: kGold,
                  value: _faceId,
                  onChanged: (val) => setState(() => _faceId = val),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.1)),
                SwitchListTile(
                  title: const Text('Location Services', style: TextStyle(color: Colors.white)),
                  activeColor: kGold,
                  value: _location,
                  onChanged: (val) => setState(() => _location = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
