import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  final LocalAuthentication _localAuth = LocalAuthentication();

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  // ─── Helpers ────────────────────────────────────────────────────────────────

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  // ─── Init ────────────────────────────────────────────────────────────────────

  Future<void> tryAutoLogin() async {
    final token = await AuthService.getToken();
    if (token == null) return;
    final profile = await AuthService.getProfile();
    if (profile != null) {
      _user = profile;
      notifyListeners();
    }
  }

  // ─── Register ────────────────────────────────────────────────────────────────

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final data = await AuthService.register(
          name: name, email: email, password: password);
      if (data['success'] == true) {
        await AuthService.saveToken(data['token']);
        _user = UserModel.fromJson(data['user']);
        _setLoading(false);
        return true;
      } else {
        _setError(data['message'] ?? 'Registration failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ─── Login ──────────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final data =
          await AuthService.login(email: email, password: password);
      if (data['success'] == true) {
        await AuthService.saveToken(data['token']);
        _user = UserModel.fromJson(data['user']);
        _setLoading(false);
        return true;
      } else {
        _setError(data['message'] ?? 'Login failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ─── Fingerprint Auth ────────────────────────────────────────────────────────

  Future<bool> isBiometricAvailable() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck && isSupported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics({String reason = 'Verify your fingerprint'}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> enableFingerprint() async {
    _setLoading(true);
    _setError(null);
    try {
      // First authenticate on device
      final biometricOk = await authenticateWithBiometrics(
          reason: 'Confirm your fingerprint to enable biometric login');
      if (!biometricOk) {
        _setError('Biometric authentication failed');
        _setLoading(false);
        return false;
      }

      final data = await AuthService.enableFingerprint();
      if (data['success'] == true) {
        final fpToken = data['fingerprintToken'] as String;
        final email = _user!.email;
        await AuthService.saveFingerprintToken(fpToken, email);
        _user = _user!.copyWith(fingerprintEnabled: true);
        _setLoading(false);
        return true;
      } else {
        _setError(data['message'] ?? 'Failed to enable fingerprint');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> disableFingerprint() async {
    _setLoading(true);
    _setError(null);
    try {
      final data = await AuthService.disableFingerprint();
      if (data['success'] == true) {
        // only remove biometric data, keep auth token so user stays logged in
        await AuthService.clearFingerprintData();
        _user = _user!.copyWith(fingerprintEnabled: false);
        _setLoading(false);
        return true;
      } else {
        _setError(data['message'] ?? 'Failed to disable fingerprint');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> fingerprintLogin() async {
    _setLoading(true);
    _setError(null);
    try {
      // Verify on device first
      final biometricOk = await authenticateWithBiometrics(
          reason: 'Scan your fingerprint to login');
      if (!biometricOk) {
        _setError('Fingerprint not recognized');
        _setLoading(false);
        return false;
      }

      final fpToken = await AuthService.getFingerprintToken();
      final email = await AuthService.getSavedEmail();

      if (fpToken == null || email == null) {
        _setError('Fingerprint not set up. Please login with password first.');
        _setLoading(false);
        return false;
      }

      final data = await AuthService.fingerprintLogin(
          email: email, fingerprintToken: fpToken);

      if (data['success'] == true) {
        await AuthService.saveToken(data['token']);
        _user = UserModel.fromJson(data['user']);
        _setLoading(false);
        return true;
      } else {
        _setError(data['message'] ?? 'Fingerprint login failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ─── Logout ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    // remove only the normal auth token; keep fingerprint data so the login
    // screen can still offer biometric login after the user signs out.
    await AuthService.clearAuthToken();
    _user = null;
    notifyListeners();
  }
}
