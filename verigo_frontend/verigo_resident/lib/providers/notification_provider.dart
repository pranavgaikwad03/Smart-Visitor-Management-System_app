import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String notificationType;
  final DateTime createdAt;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.createdAt,
    required this.isRead,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      notificationType: json['notification_type'] as String? ?? 'general',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }
}

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = <AppNotification>[];
  Timer? _pollTimer;
  bool _isLoading = false;
  String? _residentId;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> start(String residentId) async {
    _residentId = residentId;
    await fetchNotifications();
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      fetchNotifications(silent: true);
    });
  }

  void stop() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _residentId = null;
    _notifications.clear();
    notifyListeners();
  }

  Future<void> fetchNotifications({bool silent = false}) async {
    final residentId = _residentId;
    if (residentId == null || residentId.isEmpty) return;
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final uri = Uri.parse(
        '$apiBaseUrl/api/v1/resident/notifications?resident_id=$residentId',
      );
      final res = await http.get(uri, headers: apiHeaders());
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          _notifications
            ..clear()
            ..addAll(
              decoded
                  .whereType<Map<String, dynamic>>()
                  .map(AppNotification.fromJson),
            );
        }
      }
    } catch (e) {
      debugPrint('Fetch notifications error: $e');
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final residentId = _residentId;
    if (residentId == null || residentId.isEmpty) return;
    try {
      final uri = Uri.parse(
        '$apiBaseUrl/api/v1/resident/notifications/$notificationId/read?resident_id=$residentId',
      );
      await http.patch(uri, headers: apiHeaders());
      await fetchNotifications(silent: true);
    } catch (e) {
      debugPrint('Mark notification read error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final residentId = _residentId;
    if (residentId == null || residentId.isEmpty) return;
    try {
      final uri = Uri.parse(
        '$apiBaseUrl/api/v1/resident/notifications/read-all?resident_id=$residentId',
      );
      await http.patch(uri, headers: apiHeaders());
      await fetchNotifications(silent: true);
    } catch (e) {
      debugPrint('Mark all notifications read error: $e');
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
