// ignore_for_file: use_build_context_synchronously

import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../app_theme.dart';
import '../widgets/momentora_logo.dart';
import '../main.dart';
import '../constants/countries.dart';
import 'account/terms_privacy_screen.dart';

/// Shown while auth state is loading.
class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: const Center(child: CircularProgressIndicator(color: kGold)),
      ),
    );
  }
}

/// Login screen (OTP, Google, Apple).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.auth});

  final FirebaseAuth auth;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum LoginMethod { phone, email }

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final FirebaseAuth _auth;
  bool _isBusy = false;
  String _selectedCountryCode = "+91";
  bool _otpSent = false;
  String? _verificationId;
  LoginMethod _currentMethod = LoginMethod.phone;

  @override
  void initState() {
    super.initState();
    _auth = widget.auth;
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  bool _isPhoneNumber(String input) {
    final normalized = input.replaceAll(RegExp(r'\s+'), '');
    return RegExp(r'^\+?\d{7,}$').hasMatch(normalized);
  }

  Future<void> _sendOtp() async {
    final input = _identifierController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter phone number to continue')),
      );
      return;
    }

    setState(() {
      _isBusy = true;
    });

    // Bypass Firebase verification to avoid BILLING_NOT_ENABLED
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _verificationId = 'mock_verification';
          _otpSent = true;
          _isBusy = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mock OTP sent. Use 1996 to login.')),
        );
      }
    });
  }

  Future<void> _verifyOtp() async {
    final code = _otpController.text.trim();
    if (code.isEmpty || _verificationId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter OTP to continue')));
      return;
    }
    setState(() {
      _isBusy = true;
    });
    
    try {
      if (code == '1996') {
        // Force navigation to dashboard instead of mock auth to ensure it works
        // without enabling Anonymous Firebase Auth on the backend
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (ctx) => OwnerDashboardScreen(
                onLogout: () {
                   Navigator.of(ctx).pushAndRemoveUntil(
                     MaterialPageRoute(builder: (_) => AuthScreen(auth: _auth)),
                     (route) => false,
                   );
                }
              ),
            ),
          );
        }
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: code,
        );
        await _auth.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'OTP verification failed')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Google sign-in failed')),
      );
    }
  }

  Future<void> _signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      await _auth.signInWithCredential(oauthCredential);
    } on SignInWithAppleException catch (error) {
      final errorMessage = error.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage.isNotEmpty ? errorMessage : 'Apple sign-in failed',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavyDark, kNavyMid, kNavyLight],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GlassSurface(
                padding: 32,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 24),
                    const Center(
                      child: Hero(
                        tag: 'momentora_logo_hero',
                        child: MomentoraLogo(size: 64),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'Momentora',
                        style: TextStyle(
                          color: kGold,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        'Sign in to continue',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Method Switcher
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: kNavyMid.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildMethodToggle(
                              label: 'Phone',
                              icon: Icons.phone_android,
                              isActive: _currentMethod == LoginMethod.phone,
                              onTap: () => setState(() => _currentMethod = LoginMethod.phone),
                            ),
                            _buildMethodToggle(
                              label: 'Email',
                              icon: Icons.email_outlined,
                              isActive: _currentMethod == LoginMethod.email,
                              onTap: () => setState(() => _currentMethod = LoginMethod.email),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    if (_currentMethod == LoginMethod.phone) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(color: kGold.withValues(alpha: 0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCountryCode,
                                dropdownColor: kNavyMid,
                                style: const TextStyle(color: kGold, fontWeight: FontWeight.bold),
                                items: globeCountries.map((country) {
                                  return DropdownMenuItem<String>(
                                    value: country['code'],
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(country['flag']!, style: const TextStyle(fontSize: 18)),
                                        const SizedBox(width: 8),
                                        Text(country['code']!.split('-')[0]), // Remove suffixes like -CA
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) => setState(() => _selectedCountryCode = val!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _identifierController,
                              onChanged: (value) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                hintText: 'XXXXXXXXXX',
                                suffixIcon: _identifierController.text.length == 10
                                    ? IconButton(
                                        icon: const Icon(Icons.check_circle, color: Colors.greenAccent),
                                        onPressed: _sendOtp,
                                        tooltip: 'Send OTP',
                                      )
                                    : null,
                              ),
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_otpSent) ...[
                        TextField(
                          controller: _otpController,
                          onChanged: (value) {
                            if (value.length == 4) {
                              _verifyOtp();
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'OTP code',
                            hintText: 'XXXX',
                            prefixIcon: Icon(Icons.lock_outline, color: kGold),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      FilledButton(
                        onPressed: _isBusy ? null : (_otpSent ? _verifyOtp : _sendOtp),
                        child: Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
                      ),
                    ] else ...[
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined, color: kGold),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline, color: kGold),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _isBusy ? null : _loginWithEmail,
                        child: const Text('Login'),
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _signInWithGoogle,
                      icon: const Icon(Icons.account_circle, color: kGold),
                      label: const Text('Continue with Google'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _signInWithApple,
                      icon: const Icon(Icons.apple, color: kGold),
                      label: const Text('Continue with Apple'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPrivacyScreen(title: 'Terms & Conditions', content: dummyTerms))),
                          child: const Text('Terms & Conditions', style: TextStyle(color: kGold, fontSize: 11)),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPrivacyScreen(title: 'Privacy Policy', content: dummyPrivacy))),
                          child: const Text('Privacy Policy', style: TextStyle(color: kGold, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children: [
                        const Text(
                          'Need Help?',
                          style: TextStyle(color: Colors.white30, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.email_outlined, color: kGold, size: 14),
                            const SizedBox(width: 4),
                            const Text(
                              'support@momentora.com',
                              style: TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.phone_outlined, color: kGold, size: 14),
                            const SizedBox(width: 4),
                            const Text(
                              '+91 98765 43210',
                              style: TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodToggle({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? kGold : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? kNavyDark : Colors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isActive ? kNavyDark : Colors.white70,
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loginWithEmail() async {
    setState(() => _isBusy = true);
    await Future.delayed(const Duration(seconds: 1)); // Simulation
    setState(() => _isBusy = false);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => OwnerDashboardScreen(
            onLogout: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => AuthScreen(auth: _auth)),
            ),
          ),
        ),
      );
    }
  }
}
