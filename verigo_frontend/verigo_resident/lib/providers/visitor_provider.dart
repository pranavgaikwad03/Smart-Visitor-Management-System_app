import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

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
  final String? societyId;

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
    this.societyId,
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
      societyId: json['societyId'] as String?,
    );
  }
}

/// Backend-agnostic visitor list. Wire to your API (e.g. GET /api/v1/visitors?residentId=...).
class VisitorProvider extends ChangeNotifier {
  final List<Visitor> _visitors = <Visitor>[];
  bool _isLoading = false;
  String? _inFlightResidentId;

  List<Visitor> get visitors => List<Visitor>.unmodifiable(_visitors);
  bool get isLoading => _isLoading;

  Future<void> loadVisitors(String residentId, {bool force = false}) async {
    if (residentId.isEmpty) {
      _visitors.clear();
      notifyListeners();
      return;
    }
    if (!force && _inFlightResidentId == residentId) return;
    _inFlightResidentId = residentId;
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/resident/visitors').replace(
        queryParameters: {'resident_id': residentId},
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
      debugPrint('load resident visitors error: $e');
    } finally {
      _isLoading = false;
      if (_inFlightResidentId == residentId) {
        _inFlightResidentId = null;
      }
      notifyListeners();
    }
  }

  Visitor? getVisitorById(String id) {
    try {
      return _visitors.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }
}
