import 'package:flutter/material.dart';

const Color background = Color(0xFF131313);

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OBD2 Configuration',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _buildSettingTile(
              icon: Icons.speed,
              title: 'Polling Rate',
              subtitle: 'Adjust telemetry refresh rate',
              onTap: () {},
            ),
            const Divider(color: Colors.grey, height: 1),
            _buildSettingTile(
              icon: Icons.devices,
              title: 'Connected Adapter',
              subtitle: 'View Bluetooth device info',
              onTap: () {},
            ),
            const Divider(color: Colors.grey, height: 1),
            _buildSettingTile(
              icon: Icons.info,
              title: 'About',
              subtitle: 'App version: 0.10.2',
              onTap: () {},
            ),
            const Divider(color: Colors.grey, height: 1),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue, size: 30),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}