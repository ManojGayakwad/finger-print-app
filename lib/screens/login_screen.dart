import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _hasFingerprintSetup = false;
  String? _savedEmail;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _slideCtrl.forward();
    _checkFingerprintSetup();
  }

  Future<void> _checkFingerprintSetup() async {
    final fpToken = await AuthService.getFingerprintToken();
    final email = await AuthService.getSavedEmail();
    if (mounted) {
      setState(() {
        // fingerprint is considered set up if we have a token, even if the email
        // wasn't saved for some reason.  We still record the email for display.
        _hasFingerprintSetup = fpToken != null;
        if (email != null) {
          _savedEmail = email;
          _emailCtrl.text = email; // prefills email field for convenience
        }
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF6C63FF),
    ));
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showSnack(auth.errorMessage ?? 'Login failed');
    }
  }

  Future<void> _fingerprintLogin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.fingerprintLogin();
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showSnack(auth.errorMessage ?? 'Fingerprint login failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: SlideTransition(
                position: _slideAnim,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFFB06EFF)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.4),
                                blurRadius: 20,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.fingerprint,
                              size: 48, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text('Welcome back',
                          style: GoogleFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('Login to your account',
                          style: GoogleFonts.outfit(
                              fontSize: 14, color: Colors.white54)),
                      const SizedBox(height: 32),

                      // Email
                      CustomTextField(
                        controller: _emailCtrl,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Email is required' : null,
                      ),
                      const SizedBox(height: 16),

                      // Password
                      CustomTextField(
                        controller: _passCtrl,
                        label: 'Password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Password is required' : null,
                      ),
                      const SizedBox(height: 28),

                      // Login button
                      GradientButton(
                        label: 'Login',
                        isLoading: auth.isLoading,
                        onTap: _login,
                      ),

                      // second option: login with fingerprint
                      if (_hasFingerprintSetup) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: auth.isLoading ? null : _fingerprintLogin,
                          icon: const Icon(Icons.fingerprint, color: Colors.white),
                          label: Text(
                            _savedEmail != null
                                ? 'Login with fingerprint as $_savedEmail'
                                : 'Login with fingerprint',
                            style: GoogleFonts.outfit(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ],


                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () =>
                              Navigator.pushNamed(context, '/register'),
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.outfit(color: Colors.white54),
                              children: [
                                const TextSpan(text: "Don't have an account? "),
                                TextSpan(
                                    text: 'Sign up',
                                    style: const TextStyle(
                                        color: Color(0xFF6C63FF),
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
