import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, ${user?.name.split(' ').first ?? 'User'} 👋',
                            style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text(user?.email ?? '',
                            style: GoogleFonts.outfit(
                                fontSize: 13, color: Colors.white54)),
                      ],
                    ),
                    // Avatar
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFFB06EFF)],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          (user?.name.isNotEmpty == true)
                              ? user!.name[0].toUpperCase()
                              : 'U',
                          style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Status card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _StatusCard(
                    fingerprintEnabled: user?.fingerprintEnabled ?? false),
              ),

              const SizedBox(height: 24),

              // Fingerprint action card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _ActionCard(
                  fingerprintEnabled: user?.fingerprintEnabled ?? false,
                  isLoading: auth.isLoading,
                  onToggle: () async {
                    if (user?.fingerprintEnabled == true) {
                      final ok = await auth.disableFingerprint();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Fingerprint login disabled'
                              : (auth.errorMessage ?? 'Error')),
                          backgroundColor: ok ? Colors.grey[800] : Colors.red,
                        ));
                      }
                    } else {
                      Navigator.pushNamed(context, '/fingerprint-setup');
                    }
                  },
                ),
              ),

              const Spacer(),

              // Logout
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await auth.logout();
                      if (context.mounted) {
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                    icon: const Icon(Icons.logout, color: Colors.white54),
                    label: Text('Logout',
                        style: GoogleFonts.outfit(color: Colors.white54)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final bool fingerprintEnabled;
  const _StatusCard({required this.fingerprintEnabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: fingerprintEnabled
              ? [const Color(0xFF6C63FF), const Color(0xFFB06EFF)]
              : [const Color(0xFF1E1B38), const Color(0xFF252238)],
        ),
        boxShadow: [
          BoxShadow(
            color: fingerprintEnabled
                ? const Color(0xFF6C63FF).withOpacity(0.4)
                : Colors.black26,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.fingerprint,
              size: 48,
              color: fingerprintEnabled ? Colors.white : Colors.white38),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fingerprintEnabled ? 'Fingerprint Active' : 'Fingerprint Inactive',
                  style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  fingerprintEnabled
                      ? 'You can log in using your fingerprint'
                      : 'Enable fingerprint for quick login',
                  style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fingerprintEnabled ? Colors.greenAccent : Colors.white24,
              boxShadow: fingerprintEnabled
                  ? [const BoxShadow(color: Colors.greenAccent, blurRadius: 6)]
                  : [],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final bool fingerprintEnabled;
  final bool isLoading;
  final VoidCallback onToggle;
  const _ActionCard(
      {required this.fingerprintEnabled,
      required this.isLoading,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF1E1B38),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Biometric Settings',
              style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            fingerprintEnabled
                ? 'Tap below to disable fingerprint authentication'
                : 'Tap below to set up fingerprint authentication',
            style: GoogleFonts.outfit(fontSize: 13, color: Colors.white54),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onToggle,
              icon: Icon(
                  fingerprintEnabled ? Icons.no_encryption_outlined : Icons.fingerprint,
                  color: Colors.white),
              label: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(
                      fingerprintEnabled
                          ? 'Disable Fingerprint'
                          : 'Enable Fingerprint',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: fingerprintEnabled
                    ? Colors.redAccent
                    : const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
