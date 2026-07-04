import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Map backend snake_case user to camelCase for AdminUser.fromJson.
Map<String, dynamic> _userApiToJson(Map<String, dynamic> api) {
  return {
    'id': api['id'],
    'email': api['email'],
    'fullName': api['full_name'],
    'phoneNumber': api['phone_number'],
    'role': api['role'],
    'societyId': api['society_id'],
    'societyName': api['society_name'],
    'isSocietyAdmin': api['role'] == 'SOCIETY_ADMIN',
    'createdAt': api['created_at']?.toString(),
    'status': api['status'],
  };
}

class AdminUser {
  final String id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String role;
  final String societyId;
  final String? societyName;
  final bool isSocietyAdmin;
  final DateTime? createdAt;
  final String status;

  AdminUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    required this.societyId,
    this.societyName,
    required this.isSocietyAdmin,
    required this.createdAt,
    required this.status,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      role: json['role'] as String? ?? 'SOCIETY_ADMIN',
      societyId: json['societyId'] as String? ?? '',
      societyName: json['societyName'] as String?,
      isSocietyAdmin: json['isSocietyAdmin'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }
}

/// Backend-agnostic. Wire to your API (e.g. GET/POST/DELETE /api/v1/users or /admins).
class UserProvider extends ChangeNotifier {
  final List<AdminUser> _admins = <AdminUser>[];
  bool _isLoading = false;
  String? _selectedSocietyId;

  List<AdminUser> get admins => List<AdminUser>.unmodifiable(_admins);
  List<AdminUser> get adminsForSelectedSociety {
    if (_selectedSocietyId == null) return _admins;
    return _admins.where((a) => a.societyId == _selectedSocietyId).toList();
  }
  bool get isLoading => _isLoading;
  String? get selectedSocietyId => _selectedSocietyId;

  void setSelectedSociety(String? societyId) {
    _selectedSocietyId = societyId;
    notifyListeners();
  }

  Future<void> loadAdmins({String? societyId}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final queryParams = <String, String>{'role': 'SOCIETY_ADMIN'};
      if (societyId != null && societyId.isNotEmpty) {
        queryParams['society_id'] = societyId;
      }
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users').replace(
        queryParameters: queryParams,
      );
      final res = await http.get(uri, headers: apiHeaders());
      _admins.clear();
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>?;
        if (list != null) {
          for (final e in list) {
            final map = e as Map<String, dynamic>;
            _admins.add(AdminUser.fromJson(_userApiToJson(map)));
          }
        }
      }
    } catch (e) {
      debugPrint('loadAdmins error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAdmin({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String societyId,
    String? societyName,
    bool isSocietyAdmin = true,
    String? password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users');
      final body = {
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': 'SOCIETY_ADMIN',
        'society_id': societyId,
        if (password != null && password.isNotEmpty) 'plain_password': password,
      };
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode(body),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        _admins.insert(0, AdminUser.fromJson(_userApiToJson(map)));
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('createAdmin error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAdmin(String adminId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users/$adminId');
      final res = await http.delete(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        _admins.removeWhere((a) => a.id == adminId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('deleteAdmin error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
