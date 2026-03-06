import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class AuthService {
  // Change this to your machine's IP if running on a physical device
  static const String baseUrl = 'https://finger-print-auth.onrender.com/api';
  static const _storage = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _fingerprintTokenKey = 'fingerprint_token';
  static const String _userEmailKey = 'user_email';

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ─── Token Storage ──────────────────────────────────────────────────────────

  static Future<void> saveToken(String token) async =>
      await _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() async =>
      await _storage.read(key: _tokenKey);

  static Future<void> saveFingerprintToken(String token, String email) async {
    await _storage.write(key: _fingerprintTokenKey, value: token);
    await _storage.write(key: _userEmailKey, value: email);
  }

  static Future<String?> getFingerprintToken() async =>
      await _storage.read(key: _fingerprintTokenKey);

  static Future<String?> getSavedEmail() async =>
      await _storage.read(key: _userEmailKey);

  static Future<void> clearAll() async => await _storage.deleteAll();

  /// Remove only the stored authentication token, leaving biometric data intact.
  /// Used when the user logs out but wants to stay configured for fingerprint login.
  static Future<void> clearAuthToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Remove only biometric-related data (fingerprint token and saved email) from secure storage.
  /// Used when the user disables fingerprint login so that the normal auth token remains.
  static Future<void> clearFingerprintData() async {
    await _storage.delete(key: _fingerprintTokenKey);
    await _storage.delete(key: _userEmailKey);
  }

  // ─── Auth ───────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<UserModel?> getProfile() async {
    final token = await getToken();
    if (token == null) return null;
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: _headers(token: token),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return UserModel.fromJson(data['user']);
    }
    return null;
  }

  // ─── Fingerprint ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> enableFingerprint() async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/fingerprint/enable'),
      headers: _headers(token: token),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> disableFingerprint() async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/fingerprint/disable'),
      headers: _headers(token: token),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> fingerprintLogin({
    required String email,
    required String fingerprintToken,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/fingerprint/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'fingerprintToken': fingerprintToken}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getFingerprintStatus() async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/fingerprint/status'),
      headers: _headers(token: token),
    );
    return jsonDecode(response.body);
  }
}
