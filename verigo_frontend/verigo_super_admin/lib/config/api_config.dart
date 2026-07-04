import 'package:flutter/foundation.dart';

/// Backend API base URL.
///
/// Override with:
/// `--dart-define=API_BASE_URL=http://<host-ip>:8000`
const String _apiBaseUrlFromEnv = String.fromEnvironment('API_BASE_URL', defaultValue: '');

final String apiBaseUrl = _apiBaseUrlFromEnv.isNotEmpty
    ? _apiBaseUrlFromEnv
    : (kIsWeb
          ? 'http://127.0.0.1:8000'
          : (defaultTargetPlatform == TargetPlatform.android
                ? 'http://10.0.2.2:8000'
                : 'http://127.0.0.1:8000'));

String? apiAuthToken;

Map<String, String> apiHeaders({bool json = false}) {
  return {
    if (json) 'Content-Type': 'application/json',
    if (apiAuthToken != null && apiAuthToken!.isNotEmpty)
      'Authorization': 'Bearer $apiAuthToken',
  };
}
