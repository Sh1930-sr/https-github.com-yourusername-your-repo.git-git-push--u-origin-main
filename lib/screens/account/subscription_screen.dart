import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../checkout_screen.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPlanCard(
            context,
            name: 'Basic',
            price: '₹0 / month',
            features: [
              '5 Bookings per month',
              'Standard Profile',
              'Community Support',
            ],
            isActive: false,
          ),
          const SizedBox(height: 16),
          _buildPlanCard(
            context,
            name: 'Pro',
            price: '₹100 / month',
            features: [
              'Unlimited Bookings',
              'Featured Profile',
              'Priority Support',
              'No Commission',
            ],
            isActive: true,
          ),
          const SizedBox(height: 16),
          _buildPlanCard(
            context,
            name: 'Premium',
            price: '₹149 / month',
            features: [
              'Everything in Pro',
              'Dedicated Account Manager',
              'Custom Branding',
            ],
            isActive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String name,
    required String price,
    required List<String> features,
    required bool isActive,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kNavyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? kGold : Colors.transparent,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: kGold,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Current Plan',
                style: TextStyle(
                  color: kNavyDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(color: kGold, fontSize: 20)),
          const SizedBox(height: 16),
          ...features.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check, color: kGold, size: 16),
                  const SizedBox(width: 8),
                  Text(f, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: isActive
                ? OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(
                            planName: name,
                            planPrice: price,
                          ),
                        ),
                      );
                    },
                    child: const Text('Manage Plan'),
                  )
                : FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(
                            planName: name,
                            planPrice: price,
                          ),
                        ),
                      );
                    },
                    child: const Text('Upgrade'),
                  ),
          ),
        ],
      ),
    );
  }
}
