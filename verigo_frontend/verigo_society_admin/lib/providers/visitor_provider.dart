import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Map backend snake_case visitor to camelCase for Visitor.fromJson.
Map<String, dynamic> _visitorApiToJson(Map<String, dynamic> api) {
  return {
    'id': api['id'],
    'fullName': api['full_name'],
    'company': api['company'],
    'purpose': api['purpose'],
    'hostName': api['host_name'],
    'phoneNumber': api['phone_number'],
    'checkInTime': api['check_in_time']?.toString(),
    'checkOutTime': api['check_out_time']?.toString(),
    'faceImagePath': api['face_image_path'],
    'numberPlate': api['number_plate'],
    'societyId': api['society_id'],
  };
}

class Visitor {
  final String id;
  final String fullName;
  final String company;
  final String purpose;
  final String hostName;
  final String phoneNumber;
  final DateTime checkInTime;
  DateTime? checkOutTime;
  final String? faceImagePath;
  final String? numberPlate;
  final String societyId;

  Visitor({
    required this.id,
    required this.fullName,
    required this.company,
    required this.purpose,
    required this.hostName,
    required this.phoneNumber,
    required this.checkInTime,
    this.checkOutTime,
    this.faceImagePath,
    this.numberPlate,
    required this.societyId,
  });

  bool get isCheckedOut => checkOutTime != null;

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      company: json['company'] as String? ?? '',
      purpose: json['purpose'] as String? ?? '',
      hostName: json['hostName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      checkInTime: json['checkInTime'] != null
          ? DateTime.tryParse(json['checkInTime'].toString()) ?? DateTime.now()
          : DateTime.now(),
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.tryParse(json['checkOutTime'].toString())
          : null,
      faceImagePath: json['faceImagePath'] as String?,
      numberPlate: json['numberPlate'] as String?,
      societyId: json['societyId'] as String? ?? '',
    );
  }
}

/// Backend-agnostic. Wire to your API (e.g. GET/PATCH/DELETE /api/v1/visitors).
class VisitorProvider extends ChangeNotifier {
  final List<Visitor> _visitors = <Visitor>[];
  bool _isLoading = false;

  List<Visitor> get visitors => List<Visitor>.unmodifiable(_visitors);
  List<Visitor> get activeVisitors => _visitors.where((v) => !v.isCheckedOut).toList();
  bool get isLoading => _isLoading;

  Future<void> loadVisitors(String societyId) async {
    if (societyId.isEmpty) {
      _visitors.clear();
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/visitors').replace(
        queryParameters: {'society_id': societyId},
      );
      final res = await http.get(uri, headers: apiHeaders());
      _visitors.clear();
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>?;
        if (list != null) {
          for (final e in list) {
            final map = e as Map<String, dynamic>;
            _visitors.add(Visitor.fromJson(_visitorApiToJson(map)));
          }
        }
      }
    } catch (e) {
      debugPrint('loadVisitors error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkOutVisitor(String visitorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/visitors/$visitorId/check-out');
      final res = await http.patch(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        final updated = Visitor.fromJson(_visitorApiToJson(map));
        final i = _visitors.indexWhere((v) => v.id == visitorId);
        if (i >= 0) _visitors[i] = updated;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('checkOutVisitor error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteVisitor(String visitorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/admin/visitors/$visitorId');
      final res = await http.delete(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        _visitors.removeWhere((v) => v.id == visitorId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('deleteVisitor error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
