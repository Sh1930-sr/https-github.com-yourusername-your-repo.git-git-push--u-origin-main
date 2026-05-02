import 'package:flutter/material.dart';
import '../../app_theme.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHistoryCard('Pre-Wedding Shoot', '12 Jan 2026', 'Completed', Colors.green),
          _buildHistoryCard('Baby Shoot', '05 Dec 2025', 'Cancelled', Colors.red),
          _buildHistoryCard('Corporate Event', '20 Nov 2025', 'Completed', Colors.green),
          _buildHistoryCard('Drone Mapping', '10 Oct 2025', 'Completed', Colors.green),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(String title, String date, String status, Color statusColor) {
    return Card(
      color: kNavyMid,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: kNavyDark,
          child: Icon(Icons.camera_alt, color: kGold),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(date, style: const TextStyle(color: Colors.white54)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
    );
  }
}
