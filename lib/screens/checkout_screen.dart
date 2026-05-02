import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  final String planName;
  final String planPrice;

  const CheckoutScreen({super.key, required this.planName, required this.planPrice});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedMethod = 'UPI';
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _nameHolderController = TextEditingController();

  @override
  void dispose() {
    _gstController.dispose();
    _nameHolderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Table
              GlassSurface(
                child: Column(
                  children: [
                    Text('Order Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: kGold)),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Plan', widget.planName),
                    _buildSummaryRow('Billing Cycle', 'Monthly'),
                    const Divider(color: Colors.white24, height: 32),
                    _buildSummaryRow('Total Amount', widget.planPrice, isTotal: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Billing & Name Section in Glass
              GlassSurface(
                padding: 12,
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent, colorScheme: ColorScheme.dark(primary: kGold)),
                  child: ExpansionTile(
                    title: const Text('Billing Details (Optional)', style: TextStyle(color: kGold, fontSize: 16, fontWeight: FontWeight.bold)),
                    initiallyExpanded: true,
                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameHolderController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Billing Name',
                          hintText: 'John Doe',
                          prefixIcon: Icon(Icons.person, color: kGold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _gstController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'GSTIN',
                          hintText: '22AAAAA0000A1Z5',
                          prefixIcon: Icon(Icons.business, color: kGold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              Text('Select Payment Method', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 16),
              
              GlassSurface(
                padding: 12,
                child: Column(
                  children: [
                    _buildPaymentOption(
                      id: 'UPI',
                      title: 'UPI Payment',
                      subtitle: 'Google Pay, PhonePe, Paytm, RuPay UPI',
                      icon: Icons.qr_code,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      id: 'Card',
                      title: 'Card Payment',
                      subtitle: 'RuPay, Visa, Mastercard',
                      icon: Icons.credit_card,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              GlassSurface(
                child: _selectedMethod == 'UPI' ? _buildUPIDetails() : _buildCardDetails(),
              ),
              
              const SizedBox(height: 48),
              
              FilledButton(
                onPressed: () => _processPayment(),
                child: Text('Pay ${widget.planPrice}'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: isTotal ? Colors.white : Colors.white70, fontSize: isTotal ? 18 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(color: isTotal ? kGold : Colors.white, fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildPaymentOption({required String id, required String title, required String subtitle, required IconData icon}) {
    final isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? kGold.withValues(alpha: 0.1) : kNavyMid.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? kGold : Colors.white10, width: 2),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? kGold : Colors.white70, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: kGold),
          ],
        ),
      ),
    );
  }

  Widget _buildUPIDetails() {
    return Column(
      children: [
        const Text('Enter your UPI ID', style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 12),
        const TextField(
          decoration: InputDecoration(
            hintText: 'user@upi',
            prefixIcon: Icon(Icons.alternate_email, color: kGold),
          ),
        ),
        const SizedBox(height: 16),
        const Text('OR Scan QR Code', style: TextStyle(color: Colors.white30, fontSize: 12)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.qr_code_2, size: 120, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildCardDetails() {
    return Column(
      children: [
        const TextField(
          decoration: InputDecoration(
            labelText: 'Card Number',
            hintText: 'XXXX XXXX XXXX XXXX',
            prefixIcon: Icon(Icons.credit_card, color: kGold),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: 'Expiry Date', hintText: 'MM/YY'),
                keyboardType: TextInputType.datetime,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: TextField(
                decoration: InputDecoration(labelText: 'CVV', hintText: 'XXX'),
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.security, color: Colors.greenAccent, size: 16),
            const SizedBox(width: 8),
            Text(
              'RuPay / Visa / Mastercard encryption enabled',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _processPayment() {
    // Show terms agreement first
    _showPrivacyConflictAndProceed();
  }

  void _showPrivacyConflictAndProceed() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNavyMid,
        title: const Text(
          'Privacy & Terms',
          style: TextStyle(color: kGold),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'By clicking "Confirm & Pay", you agree to Momentora\'s Terms of Service and Privacy Policy. Your payment information is encrypted and processed securely.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 12),
            Text(
              'All methods (UPI, Card, RuPay) follow the same security standards.',
              style: TextStyle(color: Colors.white30, fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _startPaymentAnimation();
            },
            child: const Text('Confirm & Pay'),
          ),
        ],
      ),
    );
  }

  void _startPaymentAnimation() {
    // Show a processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
            child: CircularProgressIndicator(color: kGold),
          ),
    );

    // Simulate payment delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close dialog

      _showSuccessDialog();
    });
  }

  Future<Uint8List> _generateInvoicePdf() async {
    final pdf = pw.Document();
    final gst = _gstController.text.trim();
    final name = _nameHolderController.text.trim();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('MOMENTORA INVOICE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              if (name.isNotEmpty) pw.Text('Bill To: $name'),
              pw.Text('Plan: ${widget.planName}'),
              pw.Text('Price: ${widget.planPrice}'),
              pw.Text('Date: ${DateTime.now().toString().split(' ')[0]}'),
              if (gst.isNotEmpty) pw.Text('GSTIN: $gst'),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text('Status: Paid via $_selectedMethod', style: pw.TextStyle(color: PdfColors.green)),
              pw.SizedBox(height: 40),
              pw.Text('Thank you for choosing Momentora!', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNavyMid,
        title: const Icon(Icons.check_circle, color: kGold, size: 60),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Payment Successful!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('You have successfully upgraded to ${widget.planName}.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInvoiceAction(
                  icon: Icons.picture_as_pdf,
                  label: 'PDF',
                  onTap: () async {
                    final pdfBytes = await _generateInvoicePdf();
                    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
                  },
                ),
                _buildInvoiceAction(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice sent to your registered email!')));
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to subscription screen
              },
              child: const Text('Return to App'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: kGold, size: 32),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
