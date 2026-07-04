import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Map backend snake_case user to camelCase for User.fromJson.
Map<String, dynamic> _userApiToJson(Map<String, dynamic> api) {
  return {
    'id': api['id'],
    'email': api['email'],
    'fullName': api['full_name'],
    'phoneNumber': api['phone_number'],
    'role': api['role'],
    'societyId': api['society_id'],
    'createdAt': api['created_at']?.toString(),
    'status': api['status'],
    'apartmentNumber': api['apartment_number'],
    'buildingName': api['building_name'],
    'badgeId': api['badge_id'],
  };
}

class User {
  final String id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String role;
  final String societyId;
  final DateTime? createdAt;
  final String status;
  final String? apartmentNumber;
  final String? buildingName;
  final String? badgeId;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    required this.societyId,
    required this.createdAt,
    required this.status,
    this.apartmentNumber,
    this.buildingName,
    this.badgeId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      role: json['role'] as String? ?? 'RESIDENT',
      societyId: json['societyId'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      status: json['status'] as String? ?? 'ACTIVE',
      apartmentNumber: json['apartmentNumber'] as String?,
      buildingName: json['buildingName'] as String?,
      badgeId: json['badgeId'] as String?,
    );
  }
}

/// Backend-agnostic. Wire to your API (e.g. GET/POST/DELETE /api/v1/users).
class UserProvider extends ChangeNotifier {
  final List<User> _users = <User>[];
  bool _isLoading = false;
  String? _filterRole;

  List<User> get users => List<User>.unmodifiable(_users);
  List<User> get residents => _users.where((u) => u.role == 'RESIDENT').toList();
  List<User> get guards => _users.where((u) => u.role == 'GUARD').toList();
  List<User> get admins => _users.where((u) => u.role == 'SOCIETY_ADMIN').toList();
  bool get isLoading => _isLoading;
  String? get filterRole => _filterRole;

  void setFilterRole(String? role) {
    _filterRole = role;
    notifyListeners();
  }

  List<User> get filteredUsers {
    if (_filterRole == null) return _users;
    return _users.where((u) => u.role == _filterRole).toList();
  }

  Future<void> loadUsers(String societyId) async {
    if (societyId.isEmpty) {
      _users.clear();
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users').replace(
        queryParameters: {'society_id': societyId},
      );
      final res = await http.get(uri, headers: apiHeaders());
      _users.clear();
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>?;
        if (list != null) {
          for (final e in list) {
            final map = e as Map<String, dynamic>;
            _users.add(User.fromJson(_userApiToJson(map)));
          }
        }
      }
    } catch (e) {
      debugPrint('loadUsers error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createUser({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String role,
    required String societyId,
    String? apartmentNumber,
    String? buildingName,
    String? badgeId,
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
        'role': role,
        'society_id': societyId,
        if (apartmentNumber != null) 'apartment_number': apartmentNumber,
        if (buildingName != null) 'building_name': buildingName,
        if (badgeId != null) 'badge_id': badgeId,
        if (password != null && password.isNotEmpty) 'plain_password': password,
      };
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode(body),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        _users.insert(0, User.fromJson(_userApiToJson(map)));
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('createUser error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserStatus(String userId, String status) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users/$userId');
      final res = await http.patch(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode({'status': status}),
      );
      if (res.statusCode == 200) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        final updated = User.fromJson(_userApiToJson(map));
        final i = _users.indexWhere((u) => u.id == userId);
        if (i >= 0) _users[i] = updated;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('updateUserStatus error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUser(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/users/$userId');
      final res = await http.delete(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        _users.removeWhere((u) => u.id == userId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('deleteUser error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
