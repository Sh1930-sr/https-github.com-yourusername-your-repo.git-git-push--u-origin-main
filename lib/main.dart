// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:table_calendar/table_calendar.dart';

import 'app_theme.dart';
import 'screens/auth_screen.dart';
import 'widgets/brand_header.dart';
import 'screens/account/profile_screen.dart';
import 'screens/account/terms_privacy_screen.dart';
import 'screens/account/settings_screen.dart';
import 'screens/account/payment_screen.dart';
import 'screens/account/subscription_screen.dart';
import 'screens/account/languages_screen.dart';
import 'screens/account/booking_history_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(); // Bypassed for UI testing
  runApp(const WeddingShootApp());
}

class WeddingShootApp extends StatelessWidget {
  const WeddingShootApp({super.key, this.auth, this.googleSignIn});

  final FirebaseAuth? auth;
  final GoogleSignIn? googleSignIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Momentora',
      theme: buildMomentoraTheme(),
      home: MomentoraSplashScreen(auth: auth, googleSignIn: googleSignIn),
    );
  }
}

class AuthGate extends StatelessWidget {
  AuthGate({super.key, FirebaseAuth? auth, GoogleSignIn? googleSignIn});

  Future<void> _handleLogout() async {
    // Dummy logout
  }

  @override
  Widget build(BuildContext context) {
    // Bypass auth for UI testing
    return OwnerDashboardScreen(onLogout: _handleLogout);
  }
}

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  RequirementStatus _sonyCameraStatus = RequirementStatus.cancelled;
  RequirementStatus _step2CameraStatus = RequirementStatus.cancelled;
  RequirementStatus _step3DroneStatus = RequirementStatus.cancelled;
  RequirementStatus _step4LedWallStatus = RequirementStatus.cancelled;
  RequirementStatus _step4BigLedWallStatus = RequirementStatus.cancelled;
  RequirementStatus _step5StreamingStatus = RequirementStatus.cancelled;
  RequirementStatus _step6AlbumStatus = RequirementStatus.cancelled;
  RequirementStatus _step7PenDriveStatus = RequirementStatus.cancelled;
  RequirementStatus _step8BabyShootStatus = RequirementStatus.cancelled;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _sonyCameraOtherController =
      TextEditingController();
  final TextEditingController _step2OtherController = TextEditingController();
  final TextEditingController _step3OtherController = TextEditingController();
  final TextEditingController _step4LedOtherController =
      TextEditingController();
  final TextEditingController _step4BigLedOtherController =
      TextEditingController();
  final TextEditingController _step5OtherController = TextEditingController();
  final TextEditingController _step6OtherController = TextEditingController();
  final TextEditingController _step7OtherController = TextEditingController();
  final TextEditingController _step8OtherController = TextEditingController();
  final TextEditingController _addressLinkController = TextEditingController();
  int _availabilityViewIndex = 0;
  String _shootType = 'Pre-Wedding';
  String _addressType = 'Home';
  DateTime? _bookingDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String _approvalStatus = 'Pending';
  String _availabilityStatus = 'Available';
  List<RequirementLine> _customRequirements = [];
  String _sonyCamera = 'Sony M4';
  final String _ownerName = 'Momentora Studio';
  final String _ownerPhone = '+91 90000 00000';
  String _step2Camera = 'Nikon Z6';
  String _step3Drone = 'DJI Air 3';
  String _step4LedWall = '6/10';
  String _step4BigLedWall = '8/12';
  String _step5Streaming = 'Live streaming';
  String _step6Album = 'Frame';
  String _step7PenDrive = '64 GB';
  String _step8BabyShoot = 'All types';
  final List<AvailabilitySlot> _slots = [
    AvailabilitySlot(
      label: 'Mon 10:00 - 12:00',
      date: DateTime.now(),
      status: SlotStatus.confirmed,
      bookedByName: 'John Doe',
      bookedByPhone: '+91 99887 76655',
      addressLink: 'https://maps.app.goo.gl/studio',
      participants: ['Lead Photographer', 'Lighting Assistant'],
    ),
    AvailabilitySlot(
      label: 'Tue 14:00 - 16:00',
      date: DateTime.now().add(const Duration(days: 1)),
      status: SlotStatus.free,
    ),
    AvailabilitySlot(
      label: 'Wed 09:00 - 11:00',
      date: DateTime.now().add(const Duration(days: 2)),
      status: SlotStatus.onHold,
      bookedByName: 'Sarah Jane',
      bookedByPhone: '+91 88776 65544',
      participants: ['Drone Pilot'],
    ),
    AvailabilitySlot(
      label: 'Fri 17:00 - 19:00',
      date: DateTime.now().add(const Duration(days: 4)),
      status: SlotStatus.confirmed,
      bookedByName: 'Michael Blue',
      bookedByPhone: '+91 77665 54433',
      addressLink: 'https://maps.app.goo.gl/garden',
    ),
  ];

  int _currentStep = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<Uint8List> _buildPdfBytes(String summaryText) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('Wedding Shoot Booking Form', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 12),
          pw.Text(summaryText),
        ],
      ),
    );
    return document.save();
  }

  Future<void> _printPdfSummary() async {
    final pdfBytes = await _buildPdfBytes(_buildSummary());
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  Future<void> _sharePdfSummary() async {
    final pdfBytes = await _buildPdfBytes(_buildSummary());
    await Printing.sharePdf(bytes: pdfBytes, filename: 'wedding_booking_form.pdf');
  }

  Future<void> _shareTextSummary() async {
    // ignore: deprecated_member_use
    await Share.share(_buildSummary(), subject: 'Wedding Shoot Booking');
  }

  Future<void> _savePdfSummary() async {
    final downloadsDir = await getDownloadsDirectory();
    final targetDir = downloadsDir ?? await getApplicationDocumentsDirectory();
    final safeTimestamp = DateTime.now().toIso8601String().replaceAll(':', '-').replaceAll('.', '-');
    final filePath = path.join(targetDir.path, 'wedding_booking_$safeTimestamp.pdf');
    final file = File(filePath);
    await file.writeAsBytes(await _buildPdfBytes(_buildSummary()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved to ${file.path}')));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _resolveOther(String value, TextEditingController controller) {
    if (value != 'Other') return value;
    final text = controller.text.trim();
    return text.isEmpty ? 'Other (not specified)' : text;
  }

  String _availabilityLabel() => _availabilityStatus;

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not set';
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Not set';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _statusLabel(RequirementStatus status) {
    return status == RequirementStatus.booked ? 'Booked' : 'Cancel';
  }

  List<RequirementLine> _buildRequirementLines() {
    return [
      RequirementLine(
        label: 'Sony camera',
        value: _resolveOther(_sonyCamera, _sonyCameraOtherController),
        status: _sonyCameraStatus,
      ),
      RequirementLine(
        label: 'Nikon/Canon camera',
        value: _resolveOther(_step2Camera, _step2OtherController),
        status: _step2CameraStatus,
      ),
      RequirementLine(
        label: 'Drone camera',
        value: _resolveOther(_step3Drone, _step3OtherController),
        status: _step3DroneStatus,
      ),
      RequirementLine(
        label: 'LED wall size',
        value: _resolveOther(_step4LedWall, _step4LedOtherController),
        status: _step4LedWallStatus,
      ),
      RequirementLine(
        label: 'Big LED wall size',
        value: _resolveOther(_step4BigLedWall, _step4BigLedOtherController),
        status: _step4BigLedWallStatus,
      ),
      RequirementLine(
        label: 'Streaming',
        value: _resolveOther(_step5Streaming, _step5OtherController),
        status: _step5StreamingStatus,
      ),
      RequirementLine(
        label: 'Album',
        value: _resolveOther(_step6Album, _step6OtherController),
        status: _step6AlbumStatus,
      ),
      RequirementLine(
        label: 'Pen drive',
        value: _resolveOther(_step7PenDrive, _step7OtherController),
        status: _step7PenDriveStatus,
      ),
      RequirementLine(
        label: 'Baby shoot props',
        value: _resolveOther(_step8BabyShoot, _step8OtherController),
        status: _step8BabyShootStatus,
      ),
      ..._customRequirements,
    ];
  }

  String _formatRequirementLine(
    String label,
    String value,
    RequirementStatus status,
  ) {
    return '$label: $value (${_statusLabel(status)})';
  }

  IconData _getIconForRequirement(String label) {
    if (label.contains('Sony')) return Icons.camera_alt;
    if (label.contains('camera')) return Icons.photo_camera;
    if (label.contains('Drone')) return Icons.flight;
    if (label.contains('LED')) return Icons.tv;
    if (label.contains('Streaming')) return Icons.live_tv;
    if (label.contains('Album')) return Icons.menu_book;
    if (label.contains('drive')) return Icons.usb;
    if (label.contains('Baby')) return Icons.child_care;
    return Icons.settings;
  }

  Widget _buildSummarySection(String title, List<_SummaryItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title.toUpperCase(), 
          style: const TextStyle(color: Colors.white30, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }

  String _buildSummary() {
    final entries = <String>[
      'Booking details',
      'Shoot type: $_shootType',
      'Date: ${_formatDate(_bookingDate)}',
      'Start time: ${_formatTime(_startTime)}',
      'End time: ${_formatTime(_endTime)}',
      'Availability: ${_availabilityLabel()}',
      'Address type: $_addressType',
      'Address link: ${_addressLinkController.text.trim().isEmpty ? 'Not set' : _addressLinkController.text.trim()}',
      'Owner approval: $_approvalStatus',
      'Booking requirements',
      ..._buildRequirementLines().map(
        (line) => _formatRequirementLine(line.label, line.value, line.status),
      ),
    ];

    final notes = _notesController.text.trim();
    if (notes.isNotEmpty) {
      entries.add('Notes: $notes');
    }
    return entries.join('\n');
  }

  Future<void> _showPopup({
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _openAccountMenu() {
    Scaffold.of(context).openDrawer();
  }

  Widget _buildAccountDrawer() {
    return Drawer(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: GlassSurface(
        padding: 0,
        borderRadius: 0,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(24, 12, 12, 24),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: kGold.withValues(alpha: 0.1))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: kGold),
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                      ),
                    ),
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: kGold,
                      child: Icon(Icons.person, color: kNavyDark, size: 36),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Account Details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Welcome back, User',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  children: [
                    _AccountMenuItem(
                      label: 'Profile',
                      icon: Icons.person_outline,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                    ),
                    _AccountMenuItem(
                      label: 'Terms & Conditions',
                      icon: Icons.description_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPrivacyScreen(title: 'Terms & Conditions', content: dummyTerms))),
                    ),
                    _AccountMenuItem(
                      label: 'Privacy Policy',
                      icon: Icons.privacy_tip_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPrivacyScreen(title: 'Privacy Policy', content: dummyPrivacy))),
                    ),
                    _AccountMenuItem(
                      label: 'Account Settings',
                      icon: Icons.settings_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen(title: 'Account Settings'))),
                    ),
                    _AccountMenuItem(
                      label: 'Credit Card',
                      icon: Icons.credit_card_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentScreen())),
                    ),
                    _AccountMenuItem(
                      label: 'Subscription Plans',
                      icon: Icons.subscriptions_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SubscriptionScreen())),
                    ),
                    _AccountMenuItem(
                      label: 'Languages',
                      icon: Icons.language_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguagesScreen())),
                    ),
                    _AccountMenuItem(
                      label: 'Booking History',
                      icon: Icons.history_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingHistoryScreen())),
                    ),
                    _AccountMenuItem(
                      label: 'General Settings',
                      icon: Icons.tune_outlined,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen(title: 'General Settings'))),
                    ),
                    _AccountMenuItem(
                      label: 'Add New Service',
                      icon: Icons.add_to_photos_outlined,
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        _showAddCustomRequirementDialog();
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  onPressed: widget.onLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _bookingDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 3),
    );
    if (picked == null) return;
    setState(() {
      _bookingDate = picked;
    });
    if (_currentStep == 0) _goToStep(1);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked == null) return;
    setState(() {
      _startTime = picked;
    });
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked == null) return;
    setState(() {
      _endTime = picked;
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _sonyCameraOtherController.dispose();
    _step2OtherController.dispose();
    _step3OtherController.dispose();
    _step4LedOtherController.dispose();
    _step4BigLedOtherController.dispose();
    _step5OtherController.dispose();
    _step6OtherController.dispose();
    _step7OtherController.dispose();
    _step8OtherController.dispose();
    _addressLinkController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildStepIndicator() {
    const steps = ['Calendar', 'Details', 'Equipment', 'Summary'];
    return Container(
      color: kNavyDark,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final stepIndex = index ~/ 2;
            return Expanded(
              child: Container(
                height: 2,
                color: stepIndex < _currentStep ? kGold : Colors.white24,
              ),
            );
          }
          final i = index ~/ 2;
          final isActive = i == _currentStep;
          final isDone = i < _currentStep;
          return GestureDetector(
            onTap: isDone ? () => _goToStep(i) : null,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? kGold : isActive ? kGold.withValues(alpha: 0.2) : kNavyMid,
                  border: Border.all(
                    color: isActive || isDone ? kGold : Colors.white30,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: isDone
                    ? const Icon(Icons.check, size: 12, color: kNavyDark)
                    : null,
              ),
          );
        }),
      ),
    );
  }

  Widget _buildPageCalendar() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        children: [
          _AvailabilitySection(
            viewIndex: _availabilityViewIndex,
            onViewChanged: (index) {
              if (index == null) return;
              setState(() => _availabilityViewIndex = index);
            },
            slots: _slots,
            onToggleSlot: (slot) {
              setState(() {
                if (slot.status == SlotStatus.free) {
                  slot.status = SlotStatus.confirmed;
                } else {
                  slot.status = SlotStatus.free;
                }
              });
              _showMessage(slot.isBooked ? 'Slot marked as booked' : 'Slot is now free');
            },
            onDateSelected: (day) {
              setState(() => _bookingDate = day);
              _goToStep(1);
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPageDetails() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        children: [
          _BookingDetailsSection(
            shootType: _shootType,
            bookingDate: _bookingDate,
            startTime: _startTime,
            endTime: _endTime,
            availabilityStatus: _availabilityStatus,
            addressType: _addressType,
            addressLinkController: _addressLinkController,
            onShootTypeChanged: (v) => setState(() => _shootType = v),
            onAddressTypeChanged: (v) => setState(() => _addressType = v),
            onSelectDate: _pickDate,
            onSelectStartTime: _pickStartTime,
            onSelectEndTime: _pickEndTime,
            onAvailabilityChanged: (v) => setState(() => _availabilityStatus = v),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildGlassInputField(TextEditingController controller, String label, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: kGold, size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  void _showAddCustomRequirementDialog() {
    final nameController = TextEditingController();
    final brandController = TextEditingController();
    final sizeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNavyMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.white12)),
        title: Row(
          children: [
            const Icon(Icons.add_task, color: kGold),
            const SizedBox(width: 12),
            const Text('New Additional Service', style: TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGlassInputField(nameController, 'Material/Service Name', Icons.inventory_2_outlined),
              const SizedBox(height: 12),
              _buildGlassInputField(brandController, 'Brand Name', Icons.branding_watermark_outlined),
              const SizedBox(height: 12),
              _buildGlassInputField(sizeController, 'Size / Details', Icons.straighten),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final String details = [
                  if (brandController.text.isNotEmpty) 'Brand: ${brandController.text}',
                  if (sizeController.text.isNotEmpty) 'Size: ${sizeController.text}',
                ].join(' | ');

                setState(() {
                  _customRequirements.add(RequirementLine(
                    label: nameController.text,
                    value: details.isEmpty ? 'N/A' : details,
                    status: RequirementStatus.cancelled,
                  ));
                });
                Navigator.pop(context);
                _showMessage('New equipment added to list');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              foregroundColor: kNavyDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Add to Equipment List', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildPageEquipment() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        children: [
          _BookingRequirementsSection(
            sonyCamera: _sonyCamera,
            step2Camera: _step2Camera,
            step3Drone: _step3Drone,
            step4LedWall: _step4LedWall,
            step4BigLedWall: _step4BigLedWall,
            step5Streaming: _step5Streaming,
            step6Album: _step6Album,
            step7PenDrive: _step7PenDrive,
            step8BabyShoot: _step8BabyShoot,
            sonyCameraStatus: _sonyCameraStatus,
            step2CameraStatus: _step2CameraStatus,
            step3DroneStatus: _step3DroneStatus,
            step4LedWallStatus: _step4LedWallStatus,
            step4BigLedWallStatus: _step4BigLedWallStatus,
            step5StreamingStatus: _step5StreamingStatus,
            step6AlbumStatus: _step6AlbumStatus,
            step7PenDriveStatus: _step7PenDriveStatus,
            step8BabyShootStatus: _step8BabyShootStatus,
            sonyCameraOtherController: _sonyCameraOtherController,
            step2OtherController: _step2OtherController,
            step3OtherController: _step3OtherController,
            step4LedOtherController: _step4LedOtherController,
            step4BigLedOtherController: _step4BigLedOtherController,
            step5OtherController: _step5OtherController,
            step6OtherController: _step6OtherController,
            step7OtherController: _step7OtherController,
            step8OtherController: _step8OtherController,
            onSonyCameraChanged: (v) => setState(() => _sonyCamera = v),
            onStep2CameraChanged: (v) => setState(() => _step2Camera = v),
            onStep3DroneChanged: (v) => setState(() => _step3Drone = v),
            onStep4LedWallChanged: (v) => setState(() => _step4LedWall = v),
            onStep4BigLedWallChanged: (v) => setState(() => _step4BigLedWall = v),
            onStep5StreamingChanged: (v) => setState(() => _step5Streaming = v),
            onStep6AlbumChanged: (v) => setState(() => _step6Album = v),
            onStep7PenDriveChanged: (v) => setState(() => _step7PenDrive = v),
            onStep8BabyShootChanged: (v) => setState(() => _step8BabyShoot = v),
            onSonyCameraStatusChanged: (v) => setState(() => _sonyCameraStatus = v),
            onStep2CameraStatusChanged: (v) => setState(() => _step2CameraStatus = v),
            onStep3DroneStatusChanged: (v) => setState(() => _step3DroneStatus = v),
            onStep4LedWallStatusChanged: (v) => setState(() => _step4LedWallStatus = v),
            onStep4BigLedWallStatusChanged: (v) => setState(() => _step4BigLedWallStatus = v),
            onStep5StreamingStatusChanged: (v) => setState(() => _step5StreamingStatus = v),
            onStep6AlbumStatusChanged: (v) => setState(() => _step6AlbumStatus = v),
            onStep7PenDriveStatusChanged: (v) => setState(() => _step7PenDriveStatus = v),
            onStep8BabyShootStatusChanged: (v) => setState(() => _step8BabyShootStatus = v),
          ),
          const SizedBox(height: 16),
          _CustomRequirementsSection(
            requirements: _customRequirements,
            onAdd: _showAddCustomRequirementDialog,
            onToggle: (idx) {
              setState(() {
                final oldReq = _customRequirements[idx];
                _customRequirements[idx] = RequirementLine(
                  label: oldReq.label,
                  value: oldReq.value,
                  status: oldReq.status == RequirementStatus.booked ? RequirementStatus.cancelled : RequirementStatus.booked,
                );
              });
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPageSummary() {
    final summary = _buildSummary();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        children: [
          GlassSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Booking Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: kGold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                _buildSummarySection('Event Info', [
                  _SummaryItem(icon: Icons.camera_alt_outlined, label: 'Shoot Type', value: _shootType),
                  _SummaryItem(icon: Icons.calendar_today_outlined, label: 'Date', value: _formatDate(_bookingDate)),
                  _SummaryItem(icon: Icons.access_time, label: 'Time', value: '${_formatTime(_startTime)} - ${_formatTime(_endTime)}'),
                  _SummaryItem(icon: Icons.location_on_outlined, label: 'Address Type', value: _addressType),
                ]),
                const Divider(color: Colors.white10, height: 32),
                _buildSummarySection('Equipment & Services', _buildRequirementLines().map((line) => 
                  _SummaryItem(
                    icon: _getIconForRequirement(line.label),
                    label: line.label,
                    value: line.value,
                    status: _statusLabel(line.status),
                  )
                ).toList()),
                if (_notesController.text.trim().isNotEmpty) ...[
                  const Divider(color: Colors.white10, height: 32),
                  _buildSummarySection('Notes', [
                    _SummaryItem(icon: Icons.notes, label: 'Additional', value: _notesController.text.trim()),
                  ]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Documents & Export',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kGold, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: summary));
                        _showMessage('Copied to clipboard');
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _printPdfSummary,
                      icon: const Icon(Icons.print, size: 18),
                      label: const Text('Print'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _sharePdfSummary,
                      icon: const Icon(Icons.picture_as_pdf, size: 18),
                      label: const Text('Share PDF'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _shareTextSummary,
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('Share'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _savePdfSummary,
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Download'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _OwnerRequestReviewSection(
            notesController: _notesController,
            onApprove: () {
              setState(() => _approvalStatus = 'Approved');
              _showMessage('Booking approved');
              _showPopup(title: 'Approved', message: 'The booking request has been approved.');
            },
            onReject: () {
              setState(() => _approvalStatus = 'Rejected');
              _showMessage('Booking rejected');
              _showPopup(title: 'Rejected', message: 'The booking request has been rejected.');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavyDark,
        elevation: 0,
        title: const Text('Momentora', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: kGold),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _buildAccountDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildPageCalendar(),
                  _buildPageDetails(),
                  _buildPageEquipment(),
                  _buildPageSummary(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: GlassSurface(
                padding: 12,
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      OutlinedButton.icon(
                        onPressed: () => _goToStep(_currentStep - 1),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back'),
                      ),
                    const Spacer(),
                    if (_currentStep < 3)
                      FilledButton.icon(
                        onPressed: () => _goToStep(_currentStep + 1),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(_currentStep == 2 ? 'Review' : 'Next'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GlassSurface(
            padding: 4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // We define 3 main spots for the slide: Home(0), Schedule(Special), Summary(3)
                // Let's map steps to positions
                double iconWidth = constraints.maxWidth / 3;
                int navIndex = 0;
                if (_currentStep == 0) navIndex = 0;
                else if (_currentStep == 3) navIndex = 2;
                else navIndex = 1; // Middle position for details/equipment or generic schedule link

                return Stack(
                  children: [
                    // Slide Indicator
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.elasticOut,
                      left: navIndex * iconWidth + (iconWidth - 50) / 2, // Center the 50x50 pill
                      top: 4,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: kGold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(color: kGold.withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 2),
                          ],
                        ),
                      ),
                    ),
                    // Navigation Icons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: () => _goToStep(0),
                          icon: Icon(Icons.home_outlined, 
                            color: navIndex == 0 ? kGold : Colors.white60, size: 28),
                          tooltip: 'Home',
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ScheduleDetailsScreen(
                                  slots: _slots,
                                  requirementLines: _buildRequirementLines(),
                                  ownerName: _ownerName,
                                  ownerPhone: _ownerPhone,
                                ),
                              ),
                            );
                          },
                          icon: Icon(Icons.calendar_month_outlined, 
                            color: navIndex == 1 ? kGold : Colors.white60, size: 28),
                          tooltip: 'Schedule Details',
                        ),
                        IconButton(
                          onPressed: () => _goToStep(3),
                          icon: Icon(Icons.description_outlined, 
                            color: navIndex == 2 ? kGold : Colors.white60, size: 28),
                          tooltip: 'Summary',
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

enum RequirementStatus { booked, cancelled }

class RequirementLine {
  const RequirementLine({
    required this.label,
    required this.value,
    required this.status,
  });

  final String label;
  final String value;
  final RequirementStatus status;
}

enum SlotStatus { free, onHold, confirmed }

class AvailabilitySlot {
  AvailabilitySlot({
    required this.label,
    required this.date,
    this.status = SlotStatus.free,
    this.bookedByName,
    this.bookedByPhone,
    this.addressLink,
    this.participants = const [],
  });

  final String label;
  final DateTime date;
  SlotStatus status;
  String? bookedByName;
  String? bookedByPhone;
  String? addressLink;
  List<String> participants;

  bool get isBooked => status != SlotStatus.free;
}

class ScheduleDetailsScreen extends StatefulWidget {
  const ScheduleDetailsScreen({
    super.key,
    required this.slots,
    required this.requirementLines,
    required this.ownerName,
    required this.ownerPhone,
  });

  final List<AvailabilitySlot> slots;
  final List<RequirementLine> requirementLines;
  final String ownerName;
  final String ownerPhone;

  @override
  State<ScheduleDetailsScreen> createState() => _ScheduleDetailsScreenState();
}

class _ScheduleDetailsScreenState extends State<ScheduleDetailsScreen> {
  void _showSlotDetails(AvailabilitySlot slot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => GlassSurface(
        padding: 24,
        borderRadius: 24,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Slot: ${slot.label}',
                    style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  _buildStatusBadge(slot.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Date: ${slot.date.day}/${slot.date.month}/${slot.date.year}',
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 20),
              if (slot.status != SlotStatus.free) ...[
                _buildInfoRow(Icons.person, 'Booked By', slot.bookedByName ?? 'Unknown'),
                _buildInfoRow(Icons.phone, 'Phone Number', slot.bookedByPhone ?? 'N/A'),
                const SizedBox(height: 12),
              ],
              if (slot.participants.isNotEmpty) ...[
                const Text('Who are all there (Team):', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: slot.participants.map((p) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kGold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: kGold.withValues(alpha: 0.2)),
                    ),
                    child: Text(p, style: const TextStyle(fontSize: 11, color: Colors.white)),
                  )).toList(),
                ),
                const SizedBox(height: 16),
              ],
              if (slot.addressLink != null) ...[
                _buildInfoRow(Icons.location_on, 'Address Link', 'View on Google Maps', isLink: true, link: slot.addressLink),
                const SizedBox(height: 16),
              ],

              if (slot.status == SlotStatus.free || slot.status == SlotStatus.onHold) ...[
                const Text('Fill Details to Book:', style: TextStyle(color: kGold, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildGlassInputField(
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  initialValue: slot.bookedByName,
                  onChanged: (v) => slot.bookedByName = v,
                ),
                const SizedBox(height: 12),
                _buildGlassInputField(
                  label: 'Phone Number',
                  icon: Icons.phone_android_outlined,
                  initialValue: slot.bookedByPhone,
                  onChanged: (v) => slot.bookedByPhone = v,
                ),
                const SizedBox(height: 20),
              ],

              const Divider(color: Colors.white10),
              const SizedBox(height: 16),
              if (slot.status == SlotStatus.onHold || slot.status == SlotStatus.free)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() => slot.status = SlotStatus.confirmed);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Booking Confirm! Sent to the person updating current status.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Confirm Booked'),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(SlotStatus status) {
    Color color;
    String text;
    switch (status) {
      case SlotStatus.confirmed:
        color = Colors.green;
        text = 'Confirmed';
        break;
      case SlotStatus.onHold:
        color = Colors.orange;
        text = 'On Hold';
        break;
      case SlotStatus.free:
        color = Colors.blueGrey;
        text = 'Free';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool isLink = false, String? link}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: kGold, size: 18),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              Text(value, style: TextStyle(color: isLink ? Colors.blueAccent : Colors.white, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassInputField({
    required String label,
    required IconData icon,
    String? initialValue,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextFormField(
        initialValue: initialValue,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
          prefixIcon: Icon(icon, color: kGold, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotItem(AvailabilitySlot slot) {
    final isConfirmed = slot.status == SlotStatus.confirmed;
    final statusColor = isConfirmed ? Colors.green : (slot.status == SlotStatus.onHold ? Colors.orange : Colors.white38);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showSlotDetails(slot),
          borderRadius: BorderRadius.circular(16),
          child: GlassSurface(
            padding: 16,
            borderRadius: 16,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isConfirmed ? Icons.check_circle : (slot.status == SlotStatus.onHold ? Icons.hourglass_top : Icons.calendar_today),
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slot.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                        isConfirmed ? 'Booking Confirmed' : (slot.status == SlotStatus.onHold ? 'Highlight: On Hold' : 'Free - Tap to Book'),
                        style: TextStyle(color: isConfirmed ? Colors.green.withValues(alpha: 0.7) : Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(slot.status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheduled = widget.slots.where((s) => s.status == SlotStatus.confirmed).toList();
    final unscheduled = widget.slots.where((s) => s.status != SlotStatus.confirmed).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Details', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: kNavyDark,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Scheduled Section
            _buildSectionHeader('Scheduled Part (Booked)', Colors.green, Icons.event_available),
            if (scheduled.isEmpty)
              const Padding(padding: EdgeInsets.all(16), child: Text('No booked bookings', style: TextStyle(color: Colors.white24)))
            else
              ...scheduled.map((s) => _buildSlotItem(s)),

            const Divider(color: Colors.white10, height: 40),

            // Unscheduled Section
            _buildSectionHeader('Unscheduled (Not Booked)', kGold, Icons.event_note),
            if (unscheduled.isEmpty)
              const Padding(padding: EdgeInsets.all(16), child: Text('No free slots', style: TextStyle(color: Colors.white24)))
            else
              ...unscheduled.map((s) => _buildSlotItem(s)),
              
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _AvailabilitySection extends StatefulWidget {
  const _AvailabilitySection({
    required this.viewIndex,
    required this.onViewChanged,
    required this.slots,
    required this.onToggleSlot,
    required this.onDateSelected,
  });

  final int viewIndex;
  final ValueChanged<int?> onViewChanged;
  final List<AvailabilitySlot> slots;
  final ValueChanged<AvailabilitySlot> onToggleSlot;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<_AvailabilitySection> createState() => _AvailabilitySectionState();
}

class _AvailabilitySectionState extends State<_AvailabilitySection> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final isWeek = widget.viewIndex == 0;
    return GlassSurface(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage Availability',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ToggleButtons(
              isSelected: [widget.viewIndex == 0, widget.viewIndex == 1],
              onPressed: widget.onViewChanged,
              fillColor: kGold.withValues(alpha: 0.25),
              selectedColor: kNavyDark,
              color: Colors.white70,
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('This Week'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('This Month'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: isWeek ? CalendarFormat.week : CalendarFormat.month,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
                widget.onDateSelected(selected);
              },
              onPageChanged: (focused) {
                setState(() => _focusedDay = focused);
              },
              calendarStyle: CalendarStyle(
                defaultTextStyle: const TextStyle(color: Colors.white),
                weekendTextStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                selectedDecoration: const BoxDecoration(
                  color: kGold,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(color: kNavyDark, fontWeight: FontWeight.w600),
                todayDecoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: const TextStyle(color: kGold, fontSize: 16, fontWeight: FontWeight.w600),
                leftChevronIcon: const Icon(Icons.chevron_left, color: kGold),
                rightChevronIcon: const Icon(Icons.chevron_right, color: kGold),
                headerPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Slot status: Free / Booked',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            ...widget.slots.map(
              (slot) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${slot.date.year}-${slot.date.month.toString().padLeft(2, '0')}-${slot.date.day.toString().padLeft(2, '0')} • ${slot.label}', style: const TextStyle(color: Colors.white)),
                subtitle: Text(slot.status == SlotStatus.confirmed ? 'Confirmed' : (slot.status == SlotStatus.onHold ? 'On Hold' : 'Free'), style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
                trailing: OutlinedButton(
                  onPressed: () => widget.onToggleSlot(slot),
                  child: Text(slot.isBooked ? 'Unblock Slot' : 'Block Slot'),
                ),
              ),
            ),
          ],
        ),
    );
  }
}

class _OwnerRequestReviewSection extends StatelessWidget {
  const _OwnerRequestReviewSection({
    required this.notesController,
    required this.onApprove,
    required this.onReject,
  });

  final TextEditingController notesController;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'New Booking Request',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text('Notes: Customer Requests', style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
          const SizedBox(height: 8),
          TextField(
            controller: notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Add customer requests or notes',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton(
                onPressed: onApprove,
                child: const Text('Approve'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onReject,
                child: const Text('Reject'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingDetailsSection extends StatelessWidget {
  const _BookingDetailsSection({
    required this.shootType,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.availabilityStatus,
    required this.addressType,
    required this.addressLinkController,
    required this.onShootTypeChanged,
    required this.onAddressTypeChanged,
    required this.onSelectDate,
    required this.onSelectStartTime,
    required this.onSelectEndTime,
    required this.onAvailabilityChanged,
  });

  final String shootType;
  final DateTime? bookingDate;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final String availabilityStatus;
  final String addressType;
  final TextEditingController addressLinkController;
  final ValueChanged<String> onShootTypeChanged;
  final ValueChanged<String> onAddressTypeChanged;
  final VoidCallback onSelectDate;
  final VoidCallback onSelectStartTime;
  final VoidCallback onSelectEndTime;
  final ValueChanged<String> onAvailabilityChanged;

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Select time';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Color _availabilityColor(String status) {
    switch (status) {
      case 'Available':
        return const Color(0xFF00C853);
      case 'Not Available':
        return const Color(0xFFD50000);
      case 'Pending':
        return const Color(0xFFFFA000);
      default:
        return Colors.grey;
    }
  }

  List<DropdownMenuItem<String>> _availabilityItems() {
    const statuses = ['Available', 'Not Available', 'Pending'];
    return statuses
        .map(
          (status) => DropdownMenuItem(
            value: status,
            child: Row(
              children: [
                _StatusDot(color: _availabilityColor(status)),
                const SizedBox(width: 8),
                Text(status),
              ],
            ),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Details',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _RequirementDropdown(
              label: 'Shoot type',
              value: shootType,
              items: const ['Pre-Wedding', 'Wedding'],
              onChanged: onShootTypeChanged,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSelectDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_formatDate(bookingDate)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSelectStartTime,
                    icon: const Icon(Icons.schedule),
                    label: Text('Start: ${_formatTime(startTime)}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSelectEndTime,
                    icon: const Icon(Icons.schedule),
                    label: Text('End: ${_formatTime(endTime)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: availabilityStatus,
              items: _availabilityItems(),
              selectedItemBuilder: (context) {
                return const ['Available', 'Not Available', 'Pending']
                    .map(
                      (status) => Row(
                        children: [
                          _StatusDot(
                            color: status == 'Available'
                                ? Color(0xFF00C853)
                                : status == 'Not Available'
                                ? Color(0xFFD50000)
                                : Color(0xFFFFA000),
                          ),
                          SizedBox(width: 8),
                          Text(status),
                        ],
                      ),
                    )
                    .toList();
              },
              onChanged: (value) {
                if (value == null) return;
                onAvailabilityChanged(value);
              },
              decoration: const InputDecoration(
                labelText: 'Availability',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            _RequirementDropdown(
              label: 'Address type',
              value: addressType,
              items: const ['Home', 'Studio', 'Outdoor', 'Other'],
              onChanged: onAddressTypeChanged,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressLinkController,
              decoration: const InputDecoration(
                labelText: 'Address link',
                hintText: 'Paste Google Maps link',
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class ApplicationSummaryScreen extends StatelessWidget {
  const ApplicationSummaryScreen({super.key, required this.summaryText});

  final String summaryText;

  Future<Uint8List> _buildPdfBytes() async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Wedding Shoot Booking Form',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text(summaryText),
        ],
      ),
    );
    return document.save();
  }

  Future<void> _printPdf(BuildContext context) async {
    final pdfBytes = await _buildPdfBytes();
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  Future<void> _sharePdf(BuildContext context) async {
    final pdfBytes = await _buildPdfBytes();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'wedding_booking_form.pdf',
    );
  }

  Future<void> _shareText(BuildContext context) async {
    // ignore: deprecated_member_use
    await Share.share(summaryText, subject: 'Wedding Shoot Booking');
  }

  Future<void> _savePdf(BuildContext context) async {
    final downloadsDir = await getDownloadsDirectory();
    final targetDir = downloadsDir ?? await getApplicationDocumentsDirectory();
    final safeTimestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final filePath = path.join(
      targetDir.path,
      'wedding_booking_$safeTimestamp.pdf',
    );
    final file = File(filePath);
    final pdfBytes = await _buildPdfBytes();
    await file.writeAsBytes(pdfBytes);

    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved to ${file.path}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavyDark,
        title: const Text('Application Summary'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking Form', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(child: SelectableText(summaryText, style: const TextStyle(color: Colors.white70))),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: summaryText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard')),
                    );
                  },
                  child: const Text('Copy'),
                ),
                OutlinedButton(
                  onPressed: () => _printPdf(context),
                  child: const Text('Print'),
                ),
                OutlinedButton(
                  onPressed: () => _sharePdf(context),
                  child: const Text('Share PDF'),
                ),
                OutlinedButton(
                  onPressed: () => _shareText(context),
                  child: const Text('Share Text'),
                ),
                OutlinedButton(
                  onPressed: () => _savePdf(context),
                  child: const Text('Download PDF'),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _BookingRequirementsSection extends StatelessWidget {
  const _BookingRequirementsSection({
    required this.sonyCamera,
    required this.step2Camera,
    required this.step3Drone,
    required this.step4LedWall,
    required this.step4BigLedWall,
    required this.step5Streaming,
    required this.step6Album,
    required this.step7PenDrive,
    required this.step8BabyShoot,
    required this.sonyCameraStatus,
    required this.step2CameraStatus,
    required this.step3DroneStatus,
    required this.step4LedWallStatus,
    required this.step4BigLedWallStatus,
    required this.step5StreamingStatus,
    required this.step6AlbumStatus,
    required this.step7PenDriveStatus,
    required this.step8BabyShootStatus,
    required this.sonyCameraOtherController,
    required this.step2OtherController,
    required this.step3OtherController,
    required this.step4LedOtherController,
    required this.step4BigLedOtherController,
    required this.step5OtherController,
    required this.step6OtherController,
    required this.step7OtherController,
    required this.step8OtherController,
    required this.onSonyCameraChanged,
    required this.onStep2CameraChanged,
    required this.onStep3DroneChanged,
    required this.onStep4LedWallChanged,
    required this.onStep4BigLedWallChanged,
    required this.onStep5StreamingChanged,
    required this.onStep6AlbumChanged,
    required this.onStep7PenDriveChanged,
    required this.onStep8BabyShootChanged,
    required this.onSonyCameraStatusChanged,
    required this.onStep2CameraStatusChanged,
    required this.onStep3DroneStatusChanged,
    required this.onStep4LedWallStatusChanged,
    required this.onStep4BigLedWallStatusChanged,
    required this.onStep5StreamingStatusChanged,
    required this.onStep6AlbumStatusChanged,
    required this.onStep7PenDriveStatusChanged,
    required this.onStep8BabyShootStatusChanged,
  });

  final String sonyCamera;
  final String step2Camera;
  final String step3Drone;
  final String step4LedWall;
  final String step4BigLedWall;
  final String step5Streaming;
  final String step6Album;
  final String step7PenDrive;
  final String step8BabyShoot;
  final RequirementStatus sonyCameraStatus;
  final RequirementStatus step2CameraStatus;
  final RequirementStatus step3DroneStatus;
  final RequirementStatus step4LedWallStatus;
  final RequirementStatus step4BigLedWallStatus;
  final RequirementStatus step5StreamingStatus;
  final RequirementStatus step6AlbumStatus;
  final RequirementStatus step7PenDriveStatus;
  final RequirementStatus step8BabyShootStatus;
  final TextEditingController sonyCameraOtherController;
  final TextEditingController step2OtherController;
  final TextEditingController step3OtherController;
  final TextEditingController step4LedOtherController;
  final TextEditingController step4BigLedOtherController;
  final TextEditingController step5OtherController;
  final TextEditingController step6OtherController;
  final TextEditingController step7OtherController;
  final TextEditingController step8OtherController;
  final ValueChanged<String> onSonyCameraChanged;
  final ValueChanged<String> onStep2CameraChanged;
  final ValueChanged<String> onStep3DroneChanged;
  final ValueChanged<String> onStep4LedWallChanged;
  final ValueChanged<String> onStep4BigLedWallChanged;
  final ValueChanged<String> onStep5StreamingChanged;
  final ValueChanged<String> onStep6AlbumChanged;
  final ValueChanged<String> onStep7PenDriveChanged;
  final ValueChanged<String> onStep8BabyShootChanged;
  final ValueChanged<RequirementStatus> onSonyCameraStatusChanged;
  final ValueChanged<RequirementStatus> onStep2CameraStatusChanged;
  final ValueChanged<RequirementStatus> onStep3DroneStatusChanged;
  final ValueChanged<RequirementStatus> onStep4LedWallStatusChanged;
  final ValueChanged<RequirementStatus> onStep4BigLedWallStatusChanged;
  final ValueChanged<RequirementStatus> onStep5StreamingStatusChanged;
  final ValueChanged<RequirementStatus> onStep6AlbumStatusChanged;
  final ValueChanged<RequirementStatus> onStep7PenDriveStatusChanged;
  final ValueChanged<RequirementStatus> onStep8BabyShootStatusChanged;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Requirements',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _RequirementDropdown(
            label: 'Sony camera',
            value: sonyCamera,
            items: const ['Sony M4', 'FX2', 'FX3', 'FX30', 'M5', 'R5', 'Other'],
            onChanged: onSonyCameraChanged,
            status: sonyCameraStatus,
            onStatusChanged: onSonyCameraStatusChanged,
          ),
          if (sonyCamera == 'Other') _OtherTextField(controller: sonyCameraOtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Nikon / Canon camera',
            value: step2Camera,
            items: const ['Nikon Z6', 'Canon Mark 3', 'Canon Mark 2', 'Other'],
            onChanged: onStep2CameraChanged,
            status: step2CameraStatus,
            onStatusChanged: onStep2CameraStatusChanged,
          ),
          if (step2Camera == 'Other') _OtherTextField(controller: step2OtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Drone camera',
            value: step3Drone,
            items: const ['DJI Air 3', 'Air 2S', 'Air 2', 'Other'],
            onChanged: onStep3DroneChanged,
            status: step3DroneStatus,
            onStatusChanged: onStep3DroneStatusChanged,
          ),
          if (step3Drone == 'Other') _OtherTextField(controller: step3OtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'LED wall size',
            value: step4LedWall,
            items: const ['6/10', '8/10', '12', '16', 'Other'],
            onChanged: onStep4LedWallChanged,
            status: step4LedWallStatus,
            onStatusChanged: onStep4LedWallStatusChanged,
          ),
          if (step4LedWall == 'Other') _OtherTextField(controller: step4LedOtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Big LED wall size',
            value: step4BigLedWall,
            items: const ['8/12', '8/16', '8/20', '10/20', 'Other'],
            onChanged: onStep4BigLedWallChanged,
            status: step4BigLedWallStatus,
            onStatusChanged: onStep4BigLedWallStatusChanged,
          ),
          if (step4BigLedWall == 'Other') _OtherTextField(controller: step4BigLedOtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Streaming',
            value: step5Streaming,
            items: const ['Live streaming', 'Live editing', 'Other'],
            onChanged: onStep5StreamingChanged,
            status: step5StreamingStatus,
            onStatusChanged: onStep5StreamingStatusChanged,
          ),
          if (step5Streaming == 'Other') _OtherTextField(controller: step5OtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Album',
            value: step6Album,
            items: const ['Frame', 'Photo book', 'Other'],
            onChanged: onStep6AlbumChanged,
            status: step6AlbumStatus,
            onStatusChanged: onStep6AlbumStatusChanged,
          ),
          if (step6Album == 'Other') _OtherTextField(controller: step6OtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Pen drive',
            value: step7PenDrive,
            items: const ['64 GB', '128 GB', '256 GB', 'Other'],
            onChanged: onStep7PenDriveChanged,
            status: step7PenDriveStatus,
            onStatusChanged: onStep7PenDriveStatusChanged,
          ),
          if (step7PenDrive == 'Other') _OtherTextField(controller: step7OtherController),
          const SizedBox(height: 12),
          _RequirementDropdown(
            label: 'Baby shoot props',
            value: step8BabyShoot,
            items: const ['All types', 'Other'],
            onChanged: onStep8BabyShootChanged,
            status: step8BabyShootStatus,
            onStatusChanged: onStep8BabyShootStatusChanged,
          ),
          if (step8BabyShoot == 'Other') _OtherTextField(controller: step8OtherController),
          ],
        ),
    );
  }
}

class _AccountMenuItem extends StatelessWidget {
  const _AccountMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }
}

class _RequirementDropdown extends StatelessWidget {
  const _RequirementDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.status,
    this.onStatusChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;
  final RequirementStatus? status;
  final ValueChanged<RequirementStatus>? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            if (status != null && onStatusChanged != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    status == RequirementStatus.booked ? 'Booked' : 'Free',
                    style: TextStyle(
                      color: status == RequirementStatus.booked ? Colors.greenAccent : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: status == RequirementStatus.booked,
                      activeColor: Colors.greenAccent,
                      inactiveThumbColor: Colors.white24,
                      inactiveTrackColor: Colors.white12,
                      onChanged: (v) {
                        onStatusChanged!(v ? RequirementStatus.booked : RequirementStatus.cancelled);
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(color: Colors.white))))
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            onChanged(value);
          },
          decoration: const InputDecoration(),
          dropdownColor: kNavyMid,
        ),
      ],
    );
  }
}

class _OtherTextField extends StatelessWidget {
  const _OtherTextField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: 'Other (type here)',
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
    this.status,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kGold.withValues(alpha: 0.8), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value, 
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)
                ),
              ],
            ),
          ),
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: status == 'Booked' ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                status!,
                style: TextStyle(
                  color: status == 'Booked' ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CustomRequirementsSection extends StatelessWidget {
  const _CustomRequirementsSection({
    required this.requirements,
    required this.onAdd,
    required this.onToggle,
  });

  final List<RequirementLine> requirements;
  final VoidCallback onAdd;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EQUIPMENT & SERVICES (CUSTOM)',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1.1),
              ),
              IconButton(
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle, color: kGold),
                tooltip: 'Add New',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (requirements.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No additional custom services.',
                  style: TextStyle(color: Colors.white24, fontSize: 12)),
            )
          else
            ...requirements.asMap().entries.map((entry) {
              final idx = entry.key;
              final req = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req.label,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                          Text(req.value,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          req.status == RequirementStatus.booked
                              ? 'Booked'
                              : 'Free',
                          style: TextStyle(
                            color: req.status == RequirementStatus.booked
                                ? Colors.greenAccent
                                : Colors.white38,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: req.status == RequirementStatus.booked,
                            activeColor: Colors.greenAccent,
                            onChanged: (_) => onToggle(idx),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, color: kGold, size: 18),
              label: const Text('New Additional Name',
                  style: TextStyle(color: kGold, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white10),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
