import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class Society {
  final String id;
  final String name;
  final String code;
  final String email;
  final String address;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final String status;
  final DateTime? createdAt;
  final int? numberOfUnits;
  final int? numberOfBuildings;

  Society({
    required this.id,
    required this.name,
    required this.code,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.status,
    required this.createdAt,
    this.numberOfUnits,
    this.numberOfBuildings,
  });

  factory Society.fromJson(Map<String, dynamic> json) {
    return Society(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? '',
      postalCode: (json['postalCode'] ?? json['postal_code']) as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
      numberOfUnits: (json['numberOfUnits'] ?? json['number_of_units'] as num?)?.toInt(),
      numberOfBuildings: (json['numberOfBuildings'] ?? json['number_of_buildings'] as num?)?.toInt(),
    );
  }
}

DateTime? _parseDateTime(dynamic v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString());
}

/// Backend-agnostic. Wire to your API (e.g. GET/POST/DELETE /api/v1/societies).
class SocietyProvider extends ChangeNotifier {
  final List<Society> _societies = <Society>[];
  bool _isLoading = false;
  String? _loadError;

  List<Society> get societies => List<Society>.unmodifiable(_societies);
  bool get isLoading => _isLoading;
  /// Set when GET /admin/societies fails (e.g. backend or DB down). Clear on success.
  String? get loadError => _loadError;

  Future<void> loadSocieties() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/societies');
      final res = await http.get(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        _societies.clear();
        final list = jsonDecode(res.body) as List<dynamic>?;
        if (list != null) {
          for (final e in list) {
            if (e is Map<String, dynamic>) {
              _societies.add(Society.fromJson(e));
            }
          }
        }
      } else {
        _loadError = 'Backend returned ${res.statusCode}. Is the server running? Check that the database is set up.';
      }
    } catch (e) {
      debugPrint('loadSocieties error: $e');
      _loadError = 'Could not load societies. Is the backend running at $apiBaseUrl?';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSociety({
    required String name,
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String address,
    required String city,
    required String state,
    required String country,
    required String postalCode,
    int? numberOfUnits,
    int? numberOfBuildings,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/societies');
      final body = <String, dynamic>{
        'name': name,
        'email': email,
        'address': address,
        'city': city,
        'state': state,
        'country': country,
        'postal_code': postalCode,
        if (numberOfUnits != null) 'number_of_units': numberOfUnits,
        if (numberOfBuildings != null) 'number_of_buildings': numberOfBuildings,
      };
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode(body),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body) as Map<String, dynamic>?;
        if (data != null) {
          _societies.insert(0, Society.fromJson(data));
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('createSociety error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSociety(String societyId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/societies/$societyId');
      final res = await http.delete(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        _societies.removeWhere((s) => s.id == societyId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('deleteSociety error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
