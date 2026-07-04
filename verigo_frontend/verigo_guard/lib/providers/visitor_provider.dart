import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Converts backend snake_case visitor map to camelCase for Visitor.fromJson.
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
    'residentId': api['resident_id'],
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
  final String? residentId;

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
    this.residentId,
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
      residentId: json['residentId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'company': company,
        'purpose': purpose,
        'hostName': hostName,
        'phoneNumber': phoneNumber,
        'checkInTime': checkInTime.toIso8601String(),
        'checkOutTime': checkOutTime?.toIso8601String(),
        'faceImagePath': faceImagePath,
        'numberPlate': numberPlate,
        'societyId': societyId,
        'residentId': residentId,
      };

  Visitor copyWith({DateTime? checkOutTime}) {
    return Visitor(
      id: id,
      fullName: fullName,
      company: company,
      purpose: purpose,
      hostName: hostName,
      phoneNumber: phoneNumber,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      faceImagePath: faceImagePath,
      numberPlate: numberPlate,
      societyId: societyId,
      residentId: residentId,
    );
  }
}

/// Backend-agnostic visitor list. Wire to your API (e.g. GET/POST /api/v1/visitors).
class VisitorProvider extends ChangeNotifier {
  final List<Visitor> _visitors = <Visitor>[];
  bool _isLoading = false;

  List<Visitor> get visitors => List<Visitor>.unmodifiable(_visitors);
  List<Visitor> get activeVisitors => _visitors.where((v) => !v.isCheckedOut).toList();
  bool get isLoading => _isLoading;

  void listenToVisitors(String societyId) {
    // TODO: Subscribe to your backend (WebSocket or polling). For now load once.
    loadVisitors(societyId);
  }

  void stopListening() {
    _visitors.clear();
    notifyListeners();
  }

  Future<void> loadVisitors(String societyId) async {
    if (societyId.isEmpty) {
      _visitors.clear();
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/guard/visitors').replace(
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

  Future<void> addVisitor(
    Visitor visitor, {
    required String societyId,
    String? residentId,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/guard/visitors');
      final body = {
        'full_name': visitor.fullName,
        'company': visitor.company,
        'purpose': visitor.purpose,
        'host_name': visitor.hostName,
        'phone_number': visitor.phoneNumber,
        'face_image_path': visitor.faceImagePath,
        'number_plate': visitor.numberPlate,
        'society_id': societyId,
        'resident_id': residentId,
      };
      final res = await http.post(
        uri,
        headers: apiHeaders(json: true),
        body: jsonEncode(body),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        _visitors.insert(0, Visitor.fromJson(_visitorApiToJson(map)));
      }
    } catch (e) {
      debugPrint('addVisitor error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkOutVisitor(Visitor visitor) async {
    _isLoading = true;
    notifyListeners();
    try {
      final uri = Uri.parse('$apiBaseUrl/api/v1/guard/visitors/${visitor.id}');
      final res = await http.patch(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        final map = jsonDecode(res.body) as Map<String, dynamic>;
        final updated = Visitor.fromJson(_visitorApiToJson(map));
        final i = _visitors.indexWhere((v) => v.id == visitor.id);
        if (i >= 0) _visitors[i] = updated;
      }
    } catch (e) {
      debugPrint('checkOutVisitor error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Visitor? findVisitorByNumberPlate(String numberPlate) {
    if (numberPlate.isEmpty) return null;
    final normalized = numberPlate.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    for (final v in _visitors) {
      if (v.numberPlate != null) {
        final vPlate = v.numberPlate!.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
        if (vPlate == normalized) return v;
      }
    }
    return null;
  }

  Visitor? findVisitorByFaceImage(String faceImagePath) {
    if (faceImagePath.isEmpty) return null;
    for (final v in _visitors) {
      if (v.faceImagePath != null && v.faceImagePath == faceImagePath) return v;
    }
    final fileName = faceImagePath.split('/').last;
    for (final v in _visitors) {
      if (v.faceImagePath != null) {
        final vFileName = v.faceImagePath!.split('/').last;
        if (vFileName.contains(fileName.split('_')[0]) ||
            fileName.contains(vFileName.split('_')[0])) return v;
      }
    }
    return null;
  }

  List<Visitor> getRegisteredVisitors() {
    final Map<String, Visitor> uniqueVisitors = {};
    for (final v in _visitors) {
      final key = v.phoneNumber.isNotEmpty ? v.phoneNumber : (v.numberPlate ?? v.id);
      if (!uniqueVisitors.containsKey(key) ||
          v.checkInTime.isAfter(uniqueVisitors[key]!.checkInTime)) {
        uniqueVisitors[key] = v;
      }
    }
    return uniqueVisitors.values.toList();
  }
}
