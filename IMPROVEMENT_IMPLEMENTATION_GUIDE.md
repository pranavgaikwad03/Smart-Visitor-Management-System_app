# VeriGo Modules - Implementation Guide for Critical Improvements

This guide provides step-by-step implementation instructions for the most critical improvements identified in the stress test report.

---

## 1. Implementing Pagination

### Step 1: Update Provider with Pagination Support

**File:** `verigo_society_admin/lib/providers/visitor_provider.dart`

```dart
import 'package:flutter/foundation.dart';

class VisitorProvider extends ChangeNotifier {
  final List<Visitor> _visitors = <Visitor>[];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _currentPage = 0;
  int _pageSize = 20;
  bool _hasMore = true;
  String? _error;

  List<Visitor> get visitors => List<Visitor>.unmodifiable(_visitors);
  List<Visitor> get activeVisitors => _visitors.where((v) => !v.isCheckedOut).toList();
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  Future<void> loadVisitors(String societyId, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
      _visitors.clear();
    }
    
    if (!_hasMore || _isLoading || _isLoadingMore) return;
    
    _isLoading = _currentPage == 0;
    _isLoadingMore = _currentPage > 0;
    _error = null;
    notifyListeners();
    
    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock: Simulate paginated response
      final mockVisitors = _generateMockVisitors(
        societyId: societyId,
        page: _currentPage,
        pageSize: _pageSize,
      );
      
      if (mockVisitors.length < _pageSize) {
        _hasMore = false;
      }
      
      _visitors.addAll(mockVisitors);
      _currentPage++;
      
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadMore(String societyId) async {
    await loadVisitors(societyId);
  }

  Future<void> refresh(String societyId) async {
    await loadVisitors(societyId, refresh: true);
  }

  // Mock data generator (remove in production)
  List<Visitor> _generateMockVisitors({
    required String societyId,
    required int page,
    required int pageSize,
  }) {
    final List<Visitor> visitors = [];
    final startIndex = page * pageSize;
    
    for (int i = 0; i < pageSize; i++) {
      final index = startIndex + i;
      visitors.add(Visitor(
        id: 'visitor_$index',
        fullName: 'Visitor $index',
        company: 'Company ${index % 10}',
        purpose: 'Meeting',
        hostName: 'Host ${index % 5}',
        phoneNumber: '+1234567890$index',
        checkInTime: DateTime.now().subtract(Duration(hours: index % 24)),
        societyId: societyId,
      ));
    }
    
    return visitors;
  }

  // ... rest of existing methods
}
```

### Step 2: Update UI with Pagination Support

**File:** `verigo_society_admin/lib/screens/visitors/visitors_list_screen.dart`

```dart
class _VisitorsListScreenState extends State<VisitorsListScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VisitorProvider>().loadVisitors(
        context.read<AuthProvider>().societyId ?? '',
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent * 0.8) {
      final provider = context.read<VisitorProvider>();
      if (provider.hasMore && !provider.isLoadingMore) {
        provider.loadMore(context.read<AuthProvider>().societyId ?? '');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visitorProvider = context.watch<VisitorProvider>();
    final visitors = _getFilteredVisitors(visitorProvider.visitors);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => visitorProvider.refresh(
          context.read<AuthProvider>().societyId ?? '',
        ),
        child: Column(
          children: [
            // ... existing header code ...
            
            Expanded(
              child: visitorProvider.isLoading && visitors.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : visitorProvider.error != null && visitors.isEmpty
                      ? _buildErrorWidget(visitorProvider.error!)
                      : visitors.isEmpty
                          ? _buildEmptyWidget()
                          : ListView.separated(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: visitors.length + 
                                (visitorProvider.isLoadingMore ? 1 : 0),
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                if (index == visitors.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                
                                final visitor = visitors[index];
                                return _buildVisitorTile(visitor, visitorProvider);
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text('Error: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<VisitorProvider>().refresh(
              context.read<AuthProvider>().societyId ?? '',
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No visitors found'),
        ],
      ),
    );
  }

  Widget _buildVisitorTile(Visitor visitor, VisitorProvider provider) {
    // ... existing visitor tile code ...
  }
}
```

---

## 2. Implementing Comprehensive Error Handling

### Step 1: Create Error Types

**File:** `lib/core/errors/api_error.dart` (create new file)

```dart
enum ApiErrorType {
  networkError,
  timeoutError,
  serverError,
  unauthorized,
  forbidden,
  notFound,
  validationError,
  unknown,
}

class ApiError {
  final ApiErrorType type;
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? details;

  ApiError({
    required this.type,
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiError.fromException(dynamic exception) {
    if (exception is DioException) {
      switch (exception.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiError(
            type: ApiErrorType.timeoutError,
            message: 'Request timed out. Please try again.',
            statusCode: exception.response?.statusCode,
          );
        case DioExceptionType.badResponse:
          final statusCode = exception.response?.statusCode;
          if (statusCode == 401) {
            return ApiError(
              type: ApiErrorType.unauthorized,
              message: 'Your session has expired. Please login again.',
              statusCode: statusCode,
            );
          } else if (statusCode == 403) {
            return ApiError(
              type: ApiErrorType.forbidden,
              message: 'You do not have permission to perform this action.',
              statusCode: statusCode,
            );
          } else if (statusCode == 404) {
            return ApiError(
              type: ApiErrorType.notFound,
              message: 'The requested resource was not found.',
              statusCode: statusCode,
            );
          } else if (statusCode != null && statusCode >= 500) {
            return ApiError(
              type: ApiErrorType.serverError,
              message: 'Server error. Please try again later.',
              statusCode: statusCode,
            );
          }
          break;
        case DioExceptionType.connectionError:
          return ApiError(
            type: ApiErrorType.networkError,
            message: 'No internet connection. Please check your network.',
          );
        default:
          break;
      }
    }
    
    return ApiError(
      type: ApiErrorType.unknown,
      message: exception.toString(),
    );
  }

  String get userFriendlyMessage {
    switch (type) {
      case ApiErrorType.networkError:
        return 'No internet connection. Please check your network and try again.';
      case ApiErrorType.timeoutError:
        return 'The request took too long. Please try again.';
      case ApiErrorType.serverError:
        return 'Server error occurred. Our team has been notified.';
      case ApiErrorType.unauthorized:
        return 'Your session has expired. Please login again.';
      case ApiErrorType.forbidden:
        return 'You do not have permission to perform this action.';
      case ApiErrorType.notFound:
        return 'The requested resource was not found.';
      case ApiErrorType.validationError:
        return message;
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
```

### Step 2: Update Provider with Error Handling

**File:** `verigo_society_admin/lib/providers/visitor_provider.dart`

```dart
import '../core/errors/api_error.dart';

class VisitorProvider extends ChangeNotifier {
  // ... existing code ...
  
  ApiError? _error;

  ApiError? get error => _error;

  Future<void> loadVisitors(String societyId, {bool refresh = false}) async {
    // ... existing pagination code ...
    
    try {
      // TODO: Replace with actual API call
      final response = await apiService.getVisitors(
        societyId: societyId,
        page: _currentPage,
        pageSize: _pageSize,
      );
      
      // ... process response ...
      
      _error = null;
    } on DioException catch (e) {
      _error = ApiError.fromException(e);
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _error = ApiError(
        type: ApiErrorType.unknown,
        message: e.toString(),
      );
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> checkOutVisitor(String visitorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await apiService.checkOutVisitor(visitorId);
      
      final index = _visitors.indexWhere((v) => v.id == visitorId);
      if (index != -1) {
        _visitors[index] = _visitors[index].copyWith(
          checkOutTime: DateTime.now(),
        );
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = ApiError.fromException(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ApiError(
        type: ApiErrorType.unknown,
        message: e.toString(),
      );
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
```

### Step 3: Create Error Display Widget

**File:** `lib/widgets/error_widget.dart` (create new file)

```dart
import 'package:flutter/material.dart';
import '../core/errors/api_error.dart';

class ErrorDisplayWidget extends StatelessWidget {
  final ApiError error;
  final VoidCallback? onRetry;

  const ErrorDisplayWidget({
    super.key,
    required this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getErrorIcon(),
              size: 64,
              color: _getErrorColor(),
            ),
            const SizedBox(height: 16),
            Text(
              error.userFriendlyMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getErrorIcon() {
    switch (error.type) {
      case ApiErrorType.networkError:
        return Icons.wifi_off;
      case ApiErrorType.timeoutError:
        return Icons.timer_off;
      case ApiErrorType.serverError:
        return Icons.error_outline;
      case ApiErrorType.unauthorized:
        return Icons.lock_outline;
      default:
        return Icons.error_outline;
    }
  }

  Color _getErrorColor() {
    switch (error.type) {
      case ApiErrorType.networkError:
        return Colors.orange;
      case ApiErrorType.timeoutError:
        return Colors.amber;
      case ApiErrorType.serverError:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
```

---

## 3. Implementing Retry Logic with Exponential Backoff

### Step 1: Create Retry Utility

**File:** `lib/core/utils/retry_util.dart` (create new file)

```dart
import 'dart:math';

class RetryUtil {
  static Future<T> retryRequest<T>({
    required Future<T> Function() request,
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempt = 0;
    
    while (attempt < maxRetries) {
      try {
        return await request();
      } catch (e) {
        attempt++;
        
        // Check if we should retry this error
        if (shouldRetry != null && !shouldRetry(e)) {
          rethrow;
        }
        
        // Don't retry on last attempt
        if (attempt >= maxRetries) {
          rethrow;
        }
        
        // Calculate exponential backoff delay
        final delay = Duration(
          milliseconds: (initialDelay.inMilliseconds * pow(2, attempt - 1)).toInt(),
        );
        
        // Add jitter to prevent thundering herd
        final jitter = Duration(
          milliseconds: Random().nextInt(500),
        );
        
        await Future.delayed(delay + jitter);
      }
    }
    
    throw Exception('Max retries exceeded');
  }
}
```

### Step 2: Use Retry in Provider

```dart
import '../core/utils/retry_util.dart';
import '../core/errors/api_error.dart';

Future<void> loadVisitors(String societyId) async {
  // ... existing code ...
  
  try {
    await RetryUtil.retryRequest(
      request: () => apiService.getVisitors(
        societyId: societyId,
        page: _currentPage,
        pageSize: _pageSize,
      ),
      maxRetries: 3,
      shouldRetry: (error) {
        // Retry on network errors and timeouts
        if (error is DioException) {
          return error.type == DioExceptionType.connectionError ||
                 error.type == DioExceptionType.connectionTimeout ||
                 error.type == DioExceptionType.receiveTimeout;
        }
        return false;
      },
    );
  } catch (e) {
    _error = ApiError.fromException(e);
    // ... handle error ...
  }
}
```

---

## 4. Implementing Secure Token Storage

### Step 1: Add Dependency

**File:** `pubspec.yaml`

```yaml
dependencies:
  flutter_secure_storage: ^9.0.0
```

### Step 2: Create Secure Storage Service

**File:** `lib/core/services/secure_storage_service.dart` (create new file)

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: IOSAccessibility.first_unlock_this_device,
    ),
  );

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: 'refresh_token', value: token);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _storage.write(
      key: 'user_data',
      value: jsonEncode(userData),
    );
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final data = await _storage.read(key: 'user_data');
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return null;
  }
}
```

### Step 3: Update Auth Provider

**File:** `verigo_guard/lib/providers/auth_provider.dart`

```dart
import 'package:flutter/foundation.dart';
import '../../core/services/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _token;
  Map<String, dynamic>? _user;

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  Map<String, dynamic>? get user => _user;

  // Load saved auth state on init
  Future<void> initialize() async {
    final savedToken = await SecureStorageService.getToken();
    final savedUser = await SecureStorageService.getUserData();
    
    if (savedToken != null && savedUser != null) {
      _token = savedToken;
      _user = savedUser;
      _isAuthenticated = true;
      notifyListeners();
      
      // Verify token is still valid
      await _verifyToken();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      // TODO: Replace with actual API call
      final response = await apiService.login(email: email, password: password);
      
      _token = response['accessToken'];
      _refreshToken = response['refreshToken'];
      _user = response['user'];
      _isAuthenticated = true;
      
      // Save to secure storage
      await SecureStorageService.saveToken(_token!);
      await SecureStorageService.saveRefreshToken(_refreshToken!);
      await SecureStorageService.saveUserData(_user!);
      
      notifyListeners();
      return true;
    } catch (e) {
      _isAuthenticated = false;
      _token = null;
      _user = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _token = null;
    _user = null;
    
    await SecureStorageService.clearAll();
    notifyListeners();
  }

  Future<bool> _verifyToken() async {
    try {
      // Verify token with backend
      await apiService.verifyToken(_token!);
      return true;
    } catch (e) {
      // Token invalid, try refresh
      return await _refreshToken();
    }
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await SecureStorageService.getRefreshToken();
      if (refreshToken == null) return false;
      
      final response = await apiService.refreshToken(refreshToken);
      
      _token = response['accessToken'];
      await SecureStorageService.saveToken(_token!);
      
      return true;
    } catch (e) {
      await logout();
      return false;
    }
  }
}
```

---

## 5. Implementing Search Functionality

### Step 1: Create Search Provider

**File:** `lib/core/providers/search_provider.dart` (create new file)

```dart
import 'package:flutter/foundation.dart';
import 'dart:async';

class SearchProvider extends ChangeNotifier {
  String _query = '';
  Timer? _debounceTimer;
  final Duration _debounceDuration = const Duration(milliseconds: 300);

  String get query => _query;

  void setQuery(String newQuery) {
    _query = newQuery;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      notifyListeners();
    });
    notifyListeners();
  }

  void clear() {
    _query = '';
    _debounceTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  List<T> filterList<T>({
    required List<T> items,
    required String Function(T) searchableText,
  }) {
    if (_query.isEmpty) return items;
    
    final lowerQuery = _query.toLowerCase();
    return items.where((item) {
      final text = searchableText(item).toLowerCase();
      return text.contains(lowerQuery);
    }).toList();
  }
}
```

### Step 2: Use Search in Visitors List

**File:** `verigo_society_admin/lib/screens/visitors/visitors_list_screen.dart`

```dart
class _VisitorsListScreenState extends State<VisitorsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  late SearchProvider _searchProvider;

  @override
  void initState() {
    super.initState();
    _searchProvider = SearchProvider();
    _searchController.addListener(() {
      _searchProvider.setQuery(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visitorProvider = context.watch<VisitorProvider>();
    final searchProvider = context.watch<SearchProvider>();
    
    final allVisitors = _getFilteredVisitors(visitorProvider.visitors);
    final filteredVisitors = searchProvider.filterList(
      items: allVisitors,
      searchableText: (visitor) => 
        '${visitor.fullName} ${visitor.company} ${visitor.phoneNumber} ${visitor.numberPlate ?? ''}',
    );

    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search visitors...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchProvider.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          // Rest of the UI with filteredVisitors
          // ...
        ],
      ),
    );
  }
}
```

---

## 6. Quick Wins - Immediate Improvements

### Add Pull-to-Refresh

```dart
RefreshIndicator(
  onRefresh: () async {
    await provider.refresh();
  },
  child: ListView(...),
)
```

### Add Loading Skeletons

```dart
// Add shimmer package
dependencies:
  shimmer: ^3.0.0

// Use in UI
if (isLoading)
  Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) => ListTile(
        leading: CircleAvatar(),
        title: Container(height: 16, color: Colors.white),
        subtitle: Container(height: 12, color: Colors.white),
      ),
    ),
  )
```

### Add Optimistic Updates

```dart
Future<bool> checkOutVisitor(String visitorId) async {
  // Optimistically update UI
  final index = _visitors.indexWhere((v) => v.id == visitorId);
  if (index != -1) {
    final original = _visitors[index];
    _visitors[index] = original.copyWith(checkOutTime: DateTime.now());
    notifyListeners();
  }
  
  try {
    await apiService.checkOutVisitor(visitorId);
    return true;
  } catch (e) {
    // Rollback on error
    if (index != -1) {
      _visitors[index] = original;
      notifyListeners();
    }
    return false;
  }
}
```

---

## Next Steps

1. **Start with High Priority Items:**
   - Implement pagination (1-2 days)
   - Add error handling (1 day)
   - Secure token storage (0.5 days)

2. **Then Medium Priority:**
   - Search functionality (1 day)
   - Retry logic (0.5 days)
   - Offline support (2-3 days)

3. **Finally Low Priority:**
   - Advanced features
   - Analytics
   - Multi-language support

Each improvement should be:
- Implemented in a separate branch
- Tested thoroughly
- Code reviewed
- Documented
