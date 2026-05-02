import 'package:flutter/material.dart';

import '../../app_theme.dart';

class TermsPrivacyScreen extends StatelessWidget {
  final String title;
  final String content;

  const TermsPrivacyScreen({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: GlassSurface(
          child: Text(
            content,
            style: const TextStyle(color: Colors.white70, height: 1.6, fontSize: 14),
          ),
        ),
      ),
    );
  }
}

// Sample content
const String dummyTerms = '''
MOMENTORA - TERMS & CONDITIONS
Last updated: April 2024

1. ACCEPTANCE of TERMS
Welcome to Momentora! By accessing or using our mobile application, you agree to comply with and be bound by these terms. If you do not agree, please do not use the service.

2. DESCRIPTION of SERVICE
Momentora provides a digital platform for booking professional wedding photography, videography, and related event services. We act as a bridge between users and studio owners.

3. USER RESPONSIBILITIES
- You must provide accurate and complete information when booking.
- You are responsible for maintaining the confidentiality of your account.
- You agree not to use the service for any illegal or unauthorized purposes.

4. BOOKING & CANCELLATIONS
- Bookings are subject to availability and final confirmation by the studio owner.
- Cancellation policies vary by service provider and will be clearly outlined during the booking process.
- Refund eligibility is determined based on the specific cancellation window.

5. INTELLECTUAL PROPERTY
All content provided within the app, including logos, designs, and text, is the property of Momentora and is protected by copyright laws.

6. LIMITATION of LIABILITY
Momentora shall not be liable for any indirect, incidental, special, or consequential damages resulting from the use or inability to use the service.

7. GOVERNING LAW
These terms shall be governed by and construed in accordance with the laws of India.

8. CONTACT US
For any questions regarding these terms, please contact:
support@momentora.com
''';

const String dummyPrivacy = '''
MOMENTORA - PRIVACY POLICY
Last updated: April 2024

1. INTRODUCTION
We respect your privacy and are committed to protecting it. This policy describes the types of information we may collect from you and our practices for collecting, using, and protecting it.

2. INFORMATION WE COLLECT
- Personal Identifiers: Name, Phone Number, Email Address.
- Booking Details: Event dates, locations, requirements.
- Usage Data: How you interact with the app.

3. HOW WE USE YOUR INFORMATION
- To provide and maintain our services.
- To notify you about changes to our services.
- To process your bookings and payments securely.
- To provide customer support and assistance.

4. DATA SECURITY
We implement industry-standard security measures, including encryption and secure servers, to protect your personal data from unauthorized access or disclosure.

5. THIRD-PARTY SERVICES
We may use third-party providers for payment processing (e.g., UPI, RuPay gateways). These providers have their own privacy policies.

6. YOUR RIGHTS
You have the right to access, correct, or delete your personal information at any time through the account settings.

7. CHANGES TO THIS POLICY
We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new policy on this page.

8. CONTACT INFORMATION
To ask questions or comment about this privacy policy, contact:
privacy@momentora.com
''';
