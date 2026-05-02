import 'package:flutter/material.dart';
import '../../app_theme.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Play Credit Card')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [kNavyMid, kNavyDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: kGold.withValues(alpha: 0.5)),
                boxShadow: [
                  BoxShadow(color: kGold.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 2),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.credit_card, color: kGold, size: 32),
                      Text('PLAY', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2)),
                    ],
                  ),
                  Text('**** **** **** 1234', style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 4)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('MOMENTORA OWNER', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      Text('12/28', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add Card feature coming soon!')));
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New Card'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
