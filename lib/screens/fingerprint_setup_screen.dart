import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';

class FingerprintSetupScreen extends StatefulWidget {
  const FingerprintSetupScreen({super.key});

  @override
  State<FingerprintSetupScreen> createState() => _FingerprintSetupScreenState();
}

class _FingerprintSetupScreenState extends State<FingerprintSetupScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  bool _checking = false;
  String _statusText = 'Place your finger on the sensor';
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final available = await auth.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _biometricAvailable = available;
        _statusText = available
            ? 'Place your finger on the sensor'
            : 'Biometric sensor not available on this device';
      });
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _enableFingerprint() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _checking = true;
      _statusText = 'Waiting for fingerprint...';
    });

    final ok = await auth.enableFingerprint();

    if (!mounted) return;
    if (ok) {
      setState(() => _statusText = '✅ Fingerprint enabled successfully!');
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } else {
      setState(() {
        _checking = false;
        _statusText = auth.errorMessage ?? 'Failed to enable fingerprint';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0E17), Color(0xFF1A1033)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),

                const Spacer(),

                // Animated fingerprint icon
                Center(
                  child: ScaleTransition(
                    scale: _pulseAnim,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFFB06EFF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C63FF).withOpacity(0.5),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.fingerprint,
                          size: 80, color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Title
                Center(
                  child: Text(
                    'Set Up Fingerprint',
                    style: GoogleFonts.outfit(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                          fontSize: 15, color: Colors.white60, height: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Steps
                _buildStep(
                    '1', 'Touch and hold the fingerprint sensor'),
                _buildStep(
                    '2', 'Lift your finger when prompted'),
                _buildStep(
                    '3', 'Repeat until enrollment is complete'),

                const Spacer(),

                // Enable button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (_checking || !_biometricAvailable)
                        ? null
                        : _enableFingerprint,
                    icon: _checking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.fingerprint, color: Colors.white),
                    label: Text(
                      _checking ? 'Verifying...' : 'Enable Fingerprint Login',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _biometricAvailable
                          ? const Color(0xFF6C63FF)
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Skip for now',
                        style: GoogleFonts.outfit(color: Colors.white38)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFB06EFF)]),
            ),
            child: Center(
              child: Text(num,
                  style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: GoogleFonts.outfit(fontSize: 13, color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
