import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Auth provider wired to VeriGo backend (login, register with society code).
class AuthProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'verigo_auth_token';
  static const _userKey = 'verigo_auth_user';

  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  String? _lastError;

  bool get isAuthenticated => _userData != null;
  Map<String, dynamic>? get user => _userData;
  String? get token => apiAuthToken;
  String? get userId => _userData?['id'] as String?;
  String? get societyId => _userData?['societyId'] as String?;
  String? get flatId => _userData?['flatId'] as String?;
  String? get role => _userData?['role'] as String?;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  AuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final userJson = await _storage.read(key: _userKey);
      if (token != null && token.isNotEmpty && userJson != null) {
        apiAuthToken = token;
        _userData = jsonDecode(userJson) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Restore session error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSession(String token, Map<String, dynamic> userData) async {
    apiAuthToken = token;
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: jsonEncode(userData));
  }

  Future<bool> login(String email, String password) async {
    _lastError = null;
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/auth/login');
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode({
          'email': email,
          'password': password,
          'remember_me': false,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final success = data['success'] as bool? ?? false;
        final payload = data['data'] as Map<String, dynamic>?;
        if (success && payload != null) {
          final user = payload['user'] as Map<String, dynamic>?;
          final token = payload['token'] as String?;
          if (user != null) {
            _userData = {
              'id': user['userId'],
              'email': user['email'],
              'fullName': user['fullName'],
              'role': user['role'],
              'societyId': user['societyId'],
              'flatId': user['flatId'],
            };
            if (token != null && token.isNotEmpty) {
              await _saveSession(token, _userData!);
            }
            notifyListeners();
            return true;
          }
        }
      }
      _lastError = _parseError(res.body, res.statusCode);
      return false;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _userData = null;
    apiAuthToken = null;
    _lastError = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String societyCode,
    String? phoneNumber,
    String? flatId,
  }) async {
    _lastError = null;
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/auth/register');
      final body = <String, dynamic>{
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': 'RESIDENT',
        'society_code': societyCode.trim().toUpperCase(),
      };
      if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
        body['phone_number'] = phoneNumber.trim();
      }
      if (flatId != null && flatId.trim().isNotEmpty) {
        body['flat_id'] = flatId.trim();
      }
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode(body),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final success = data['success'] as bool? ?? true;
        if (success) {
          return await login(email, password);
        }
      }
      _lastError = _parseError(res.body, res.statusCode);
      return false;
    } catch (e) {
      _lastError = e.toString();
      debugPrint('Register error: $e');
      return false;
    }
  }

  String? _parseError(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String) return detail;
        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map && first['msg'] != null) return first['msg'] as String;
        }
      }
    } catch (_) {}
    if (statusCode == 409) return 'Email already registered';
    if (statusCode == 422) return 'Invalid input (check password rules)';
    return 'Request failed ($statusCode)';
  }
}
