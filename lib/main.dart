import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialRole = AppRole.guard});

  final AppRole initialRole;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VisitorProvider()),
        ChangeNotifierProvider(create: (_) => RoleProvider(initialRole: initialRole)),
      ],
      child: MaterialApp(
        title: 'VeriGo',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2563EB),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: false,
            backgroundColor: Colors.transparent,
            foregroundColor: Color(0xFF0F172A),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              foregroundColor: const Color(0xFF0F172A),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2563EB)),
            ),
          ),
          cardTheme: CardTheme(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF2563EB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
          ),
          dividerColor: const Color(0xFFE2E8F0),
          listTileTheme: const ListTileThemeData(
            iconColor: Color(0xFF0F172A),
            textColor: Color(0xFF0F172A),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const LauncherScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/checkin': (_) => const CheckInScreen(),
          '/visitors': (_) => const VisitorsScreen(),
          '/face-capture': (_) => const FaceCaptureScreen(),
          '/face-match': (_) => const FaceMatchScreen(),
          '/number-plate': (_) => const NumberPlateDetectionScreen(),
          '/admin': (_) => const AdminManagementScreen(),
        },
      ),
    );
  }
}

/// Simple in-memory image store for web. Stores processed JPEG bytes and
/// returns a key like 'mem:<id>' which can be used across the app.
class InMemoryImageStore {
  static final Map<String, Uint8List> _idToBytes = <String, Uint8List>{};

  static String put(Uint8List bytes) {
    final String id = 'mem_${DateTime.now().microsecondsSinceEpoch}';
    _idToBytes[id] = bytes;
    return 'mem:$id';
  }

  static Uint8List? get(String id) {
    return _idToBytes[id];
  }
}

/// Returns an ImageProvider for avatars/thumbs depending on the platform and path.
ImageProvider<Object>? imageProviderForPath(String? path) {
  if (path == null) return null;
  if (path.startsWith('mem:')) {
    final String id = path.substring('mem:'.length);
    final bytes = InMemoryImageStore.get(id);
    if (bytes == null) return null;
    return MemoryImage(bytes);
  }
  return FileImage(File(path));
}

/// Loads and decodes an image from a path or from in-memory store (web).
Future<img.Image?> loadDecodedImageFromPath(String path) async {
  try {
    if (path.startsWith('mem:')) {
      final String id = path.substring('mem:'.length);
      final bytes = InMemoryImageStore.get(id);
      if (bytes == null) return null;
      return img.decodeImage(bytes);
    } else {
      final bytes = await File(path).readAsBytes();
      return img.decodeImage(bytes);
    }
  } catch (_) {
    return null;
  }
}

class Visitor {
  Visitor({
    required this.fullName,
    required this.company,
    required this.purpose,
    required this.hostName,
    required this.phoneNumber,
    DateTime? checkInTime,
    this.checkOutTime,
    this.faceImagePath,
    this.numberPlate,
  }) : checkInTime = checkInTime ?? DateTime.now();

  final String fullName;
  final String company;
  final String purpose;
  final String hostName;
  final String phoneNumber;
  final DateTime checkInTime;
  DateTime? checkOutTime;
  final String? faceImagePath;
  final String? numberPlate;

  bool get isCheckedOut => checkOutTime != null;
}

class VisitorProvider extends ChangeNotifier {
  final List<Visitor> _visitors = <Visitor>[];

  List<Visitor> get visitors => List<Visitor>.unmodifiable(_visitors);

  void addVisitor(Visitor visitor) {
    _visitors.insert(0, visitor);
    notifyListeners();
  }

  void checkOutVisitor(Visitor visitor) {
    visitor.checkOutTime = DateTime.now();
    notifyListeners();
  }
}

enum AppRole { guard, resident, admin }

class RoleProvider extends ChangeNotifier {
  RoleProvider({AppRole initialRole = AppRole.guard}) : _role = initialRole;
  AppRole _role;
  AppRole get role => _role;

  void setRole(AppRole newRole) {
    if (_role == newRole) return;
    _role = newRole;
    notifyListeners();
  }
}

/// Shown when running the root app. This app has no login; use verigo_frontend/verigo_guard for the login page.
class LauncherScreen extends StatelessWidget {
  const LauncherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VeriGo')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'This is the root demo app. It has no login page.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              const Text(
                'To get the login page and test with the backend, run the Guard app:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              SelectableText(
                'cd verigo_frontend\\verigo_guard\nflutter run -d chrome',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  backgroundColor: Color(0xFFE2E8F0),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
                child: const Text('Continue to demo dashboard (no login)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder for admin management. Use VeriGo Society Admin or Super Admin app for full admin features.
class AdminManagementScreen extends StatelessWidget {
  const AdminManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: const Center(
        child: Text('Admin management. Use verigo_frontend/verigo_society_admin or verigo_super_admin for full admin features.'),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visitorProvider = context.watch<VisitorProvider>();
    final totalVisitors = visitorProvider.visitors.length;
    final checkedIn = visitorProvider.visitors.where((v) => !v.isCheckedOut).length;
    final DateTime now = DateTime.now();
    final DateTime todayStart = DateTime(now.year, now.month, now.day);
    final int todayCheckIns = visitorProvider.visitors.where((v) => v.checkInTime.isAfter(todayStart)).length;
    final int todayCheckOuts = visitorProvider.visitors
        .where((v) => v.checkOutTime != null && v.checkOutTime!.isAfter(todayStart))
        .length;
    final role = context.watch<RoleProvider>().role;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visitor Management',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: role == AppRole.guard
                      ? const Color(0xFFEFF6FF)
                      : role == AppRole.admin
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  role == AppRole.guard
                      ? 'Guard'
                      : role == AppRole.admin
                          ? 'Admin'
                          : 'Resident',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: const Color(0xFF0F172A)),
                ),
              ),
            ),
          ),
          PopupMenuButton<AppRole>(
            icon: const Icon(Icons.switch_account),
            onSelected: (r) => context.read<RoleProvider>().setRole(r),
            itemBuilder: (context) => [
              const PopupMenuItem(value: AppRole.guard, child: Text('Switch to Guard')),
              const PopupMenuItem(value: AppRole.resident, child: Text('Switch to Resident')),
              const PopupMenuItem(value: AppRole.admin, child: Text('Switch to Admin')),
            ],
          ),
        ],
      ),
      drawer: const _AppNavDrawer(),
      body: Stack(
        children: [
          const _DecorBackground(),
          SafeArea(
            child: LayoutBuilder(
            builder: (context, constraints) {
              final bool wide = constraints.maxWidth >= 1000;
              final content = SingleChildScrollView(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _StatCard(label: 'Total Visitors', value: totalVisitors.toString(), icon: Icons.groups_2),
                        _StatCard(label: 'Active Now', value: checkedIn.toString(), icon: Icons.login),
                        _StatCard(label: "Today's Check-ins", value: todayCheckIns.toString(), icon: Icons.fact_check),
                        _StatCard(label: "Today's Check-outs", value: todayCheckOuts.toString(), icon: Icons.logout),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Last 7 Days', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 120,
                              child: _WeekActivity(visitors: visitorProvider.visitors),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        if (role == AppRole.guard || role == AppRole.admin)
                          FilledButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/checkin'),
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('New Check-in'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF22C55E),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        FilledButton.tonalIcon(
                          onPressed: () => Navigator.pushNamed(context, '/visitors'),
                          icon: const Icon(Icons.list_alt),
                          label: const Text('View Visitors'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0D9488),
                            foregroundColor: Colors.white,
                          ),
                        ),
                        if (role == AppRole.guard || role == AppRole.admin)
                          FilledButton.tonalIcon(
                            onPressed: () => Navigator.pushNamed(context, '/face-match'),
                            icon: const Icon(Icons.face_retouching_natural),
                            label: const Text('Face Identify'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        if (role == AppRole.admin)
                          FilledButton.tonalIcon(
                            onPressed: () => Navigator.pushNamed(context, '/admin'),
                            icon: const Icon(Icons.admin_panel_settings),
                            label: const Text('Admin Panel'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const _DashboardLists(),
                  ],
                ),
              );
              if (wide) {
                return Row(
                  children: [
                    const _AppNavRail(),
                    Expanded(child: content),
                  ],
                );
              }
              return content;
            },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(minWidth: 140),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 22, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: const Color(0xFF64748B)),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFF0F172A), fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorBackground extends StatelessWidget {
  const _DecorBackground();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -60,
          left: -40,
          child: _Blob(color: Color(0x332563EB), size: 180),
        ),
        Positioned(
          bottom: -50,
          right: -30,
          child: _Blob(color: Color(0x334F46E5), size: 160),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _AppNavDrawer extends StatelessWidget {
  const _AppNavDrawer();

  @override
  Widget build(BuildContext context) {
    final role = context.watch<RoleProvider>().role;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Visitors'),
              onTap: () => Navigator.pushNamed(context, '/visitors'),
            ),
            if (role == AppRole.guard)
              ListTile(
                leading: const Icon(Icons.person_add_alt_1),
                title: const Text('Check-in'),
                onTap: () => Navigator.pushNamed(context, '/checkin'),
              ),
            if (role == AppRole.guard)
              ListTile(
                leading: const Icon(Icons.face_retouching_natural),
                title: const Text('Face Identify'),
                onTap: () => Navigator.pushNamed(context, '/face-match'),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.switch_account),
              title: const Text('Switch Role'),
              onTap: () async {
                final selected = await showMenu<AppRole>(
                  context: context,
                  position: const RelativeRect.fromLTRB(100, 100, 0, 0),
                  items: const [
                    PopupMenuItem(value: AppRole.guard, child: Text('Guard')),
                    PopupMenuItem(value: AppRole.resident, child: Text('Resident')),
                  ],
                );
                if (selected != null) {
                  context.read<RoleProvider>().setRole(selected);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AppNavRail extends StatelessWidget {
  const _AppNavRail();

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: 0,
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard')),
        NavigationRailDestination(icon: Icon(Icons.list_alt), label: Text('Visitors')),
        NavigationRailDestination(icon: Icon(Icons.person_add_alt_1), label: Text('Check-in')),
        NavigationRailDestination(icon: Icon(Icons.face_retouching_natural), label: Text('Identify')),
      ],
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            break;
          case 1:
            Navigator.pushNamed(context, '/visitors');
            break;
          case 2:
            Navigator.pushNamed(context, '/checkin');
            break;
          case 3:
            Navigator.pushNamed(context, '/face-match');
            break;
        }
      },
    );
  }
}

class _RecentVisitors extends StatelessWidget {
  const _RecentVisitors({this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final visitors = context.watch<VisitorProvider>().visitors.take(5).toList();
    if (visitors.isEmpty) {
      return const Center(child: Text('No visitors yet.'));
    }
    return ListView.separated(
      shrinkWrap: embedded,
      physics: embedded ? const NeverScrollableScrollPhysics() : null,
      itemCount: visitors.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final visitor = visitors[index];
        return ListTile(
          leading: CircleAvatar(child: Text(visitor.fullName.isNotEmpty ? visitor.fullName[0] : '?')),
          title: Text(visitor.fullName),
          subtitle: Text('${visitor.company} • ${DateFormat('MMM d, HH:mm').format(visitor.checkInTime)}'),
          trailing: visitor.isCheckedOut
              ? const Icon(Icons.check, color: Colors.green)
              : TextButton(
                  onPressed: () => context.read<VisitorProvider>().checkOutVisitor(visitor),
                  child: const Text('Check-out'),
                ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VisitorDetailScreen(visitor: visitor),
              ),
            );
          },
        );
      },
    );
  }
}

class _ActiveVisitorsList extends StatelessWidget {
  const _ActiveVisitorsList();

  @override
  Widget build(BuildContext context) {
    final visitors = context.watch<VisitorProvider>().visitors.where((v) => !v.isCheckedOut).take(8).toList();
    if (visitors.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('Active Visitors', style: Theme.of(context).textTheme.titleMedium),
            ),
            const Divider(height: 1),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visitors.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final v = visitors[index];
                return ListTile(
                  leading: v.faceImagePath != null
                      ? Hero(
                          tag: 'visitor-face-${v.faceImagePath ?? v.fullName}',
                          child: CircleAvatar(backgroundImage: imageProviderForPath(v.faceImagePath)),
                        )
                      : CircleAvatar(child: Text(v.fullName.isNotEmpty ? v.fullName[0] : '?')),
                  title: Text(v.fullName),
                  subtitle: Text('${v.company} • Host: ${v.hostName}'),
                  trailing: TextButton(
                    onPressed: () => context.read<VisitorProvider>().checkOutVisitor(v),
                    child: const Text('Check-out'),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VisitorDetailScreen(visitor: v),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardLists extends StatelessWidget {
  const _DashboardLists();

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<VisitorProvider>().visitors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _ActiveVisitorsList(),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text('Recent Visitors', style: Theme.of(context).textTheme.titleMedium),
                ),
                const Divider(height: 1),
                recent.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('No visitors yet.')),
                      )
                    : const _RecentVisitors(embedded: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekActivity extends StatelessWidget {
  const _WeekActivity({required this.visitors});

  final List<Visitor> visitors;

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    final List<DateTime> days = List<DateTime>.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });

    int countFor(DateTime day) {
      final next = day.add(const Duration(days: 1));
      return visitors.where((v) => v.checkInTime.isAfter(day) && v.checkInTime.isBefore(next)).length;
    }

    final List<int> counts = days.map(countFor).toList();
    final int maxCount = counts.fold<int>(0, (m, c) => c > m ? c : m);
    const double chartHeight = 80;

    return SizedBox(
      height: chartHeight + 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < days.length; i++) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: maxCount == 0 ? 2 : (counts[i] / maxCount) * chartHeight,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('E').format(days[i]).substring(0, 1),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            if (i != days.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _companyController = TextEditingController();
  final _purposeController = TextEditingController();
  final _hostNameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _faceImagePath;
  String? _numberPlate;

  @override
  void dispose() {
    _fullNameController.dispose();
    _companyController.dispose();
    _purposeController.dispose();
    _hostNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visitor Check-in',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(controller: _fullNameController, label: 'Full Name', validatorMsg: 'Enter full name'),
              _buildTextField(controller: _companyController, label: 'Company', validatorMsg: 'Enter company'),
              _buildTextField(controller: _purposeController, label: 'Purpose', validatorMsg: 'Enter purpose of visit'),
              _buildTextField(controller: _hostNameController, label: 'Host Name', validatorMsg: 'Enter host name'),
              _buildTextField(controller: _phoneController, label: 'Phone Number', keyboardType: TextInputType.phone, validatorMsg: 'Enter phone number'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    final plate = await Navigator.pushNamed(context, '/number-plate') as String?;
                    if (plate != null) {
                      setState(() {
                        _numberPlate = plate;
                      });
                    }
                  },
                  icon: const Icon(Icons.directions_car),
                  label: Text(_numberPlate == null ? 'Scan Number Plate (Optional)' : 'Plate: $_numberPlate'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final visitor = Visitor(
                        fullName: _fullNameController.text.trim(),
                        company: _companyController.text.trim(),
                        purpose: _purposeController.text.trim(),
                        hostName: _hostNameController.text.trim(),
                        phoneNumber: _phoneController.text.trim(),
                        faceImagePath: _faceImagePath,
                        numberPlate: _numberPlate,
                      );
                      context.read<VisitorProvider>().addVisitor(visitor);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Visitor checked in')));
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Check-in'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    final path = await Navigator.pushNamed(context, '/face-capture') as String?;
                    if (path != null) {
                      setState(() {
                        _faceImagePath = path;
                      });
                    }
                  },
                  icon: const Icon(Icons.face),
                  label: Text(_faceImagePath == null ? 'Capture Face (Optional)' : 'Face Captured'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String validatorMsg,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => (value == null || value.trim().isEmpty) ? validatorMsg : null,
      ),
    );
  }
}

class VisitorsScreen extends StatelessWidget {
  const VisitorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final visitors = context.watch<VisitorProvider>().visitors;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visitors',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: visitors.isEmpty
          ? const Center(child: Text('No visitors yet.'))
          : ListView.separated(
              itemCount: visitors.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final visitor = visitors[index];
                final time = visitor.isCheckedOut && visitor.checkOutTime != null
                    ? 'Out: ${DateFormat('MMM d, HH:mm').format(visitor.checkOutTime!)}'
                    : 'In: ${DateFormat('MMM d, HH:mm').format(visitor.checkInTime)}';
                return ListTile(
                  leading: visitor.faceImagePath != null
                      ? Hero(
                          tag: 'visitor-face-${visitor.faceImagePath ?? visitor.fullName}',
                          child: CircleAvatar(backgroundImage: imageProviderForPath(visitor.faceImagePath)),
                        )
                      : CircleAvatar(child: Text(visitor.fullName.isNotEmpty ? visitor.fullName[0] : '?')),
                  title: Text(visitor.fullName),
                  subtitle: Text('${visitor.company} • ${visitor.purpose} • Host: ${visitor.hostName}${visitor.numberPlate != null ? ' • Plate: ${visitor.numberPlate}' : ''}\n$time'),
                  isThreeLine: true,
                  trailing: visitor.isCheckedOut
                      ? const Icon(Icons.check, color: Colors.green)
                      : TextButton(
                          onPressed: () => context.read<VisitorProvider>().checkOutVisitor(visitor),
                          child: const Text('Check-out'),
                        ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VisitorDetailScreen(visitor: visitor),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/checkin'),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Check-in'),
      ),
    );
  }
}

class FaceCaptureScreen extends StatefulWidget {
  const FaceCaptureScreen({super.key});

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _controller = controller;
    _initFuture = controller.initialize();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera not ready. Please wait...')),
        );
      }
      return;
    }
    
    try {
      await _initFuture;
      if (!_controller!.value.isInitialized) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera initialization failed. Please try again.')),
          );
        }
        return;
      }
      
      final file = await _controller!.takePicture();
      // Web-safe processing: use XFile bytes and avoid dart:io on web.
      final xBytes = await file.readAsBytes();
      final decoded = img.decodeImage(xBytes);
      if (decoded == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to process image. Please try again.')),
          );
        }
        return;
      }
      final resized = img.copyResize(decoded, width: 256);
      final jpg = img.encodeJpg(resized, quality: 85);
      if (kIsWeb) {
        final key = InMemoryImageStore.put(Uint8List.fromList(jpg));
        if (mounted) Navigator.pop(context, key);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final outPath = '${dir.path}/face_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await File(outPath).writeAsBytes(jpg);
        if (mounted) Navigator.pop(context, outPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error capturing image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Capture Face',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: (_controller == null)
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder(
              future: _initFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final isReady = _controller != null && _controller!.value.isInitialized;
                return Column(
                  children: [
                    Expanded(child: CameraPreview(_controller!)),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isReady ? _capture : null,
                            icon: const Icon(Icons.camera_alt),
                            label: Text(isReady ? 'Capture' : 'Initializing...'),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class FaceMatchScreen extends StatefulWidget {
  const FaceMatchScreen({super.key});

  @override
  State<FaceMatchScreen> createState() => _FaceMatchScreenState();
}

class _FaceMatchScreenState extends State<FaceMatchScreen> {
  String? _capturedPath;
  List<Visitor> _matches = const [];

  Future<void> _captureFace() async {
    final path = await Navigator.pushNamed(context, '/face-capture') as String?;
    if (path == null) return;
    setState(() {
      _capturedPath = path;
    });
    await _findMatches(path);
  }

  Future<void> _findMatches(String path) async {
    final target = await loadDecodedImageFromPath(path);
    if (target == null) return;
    final ref = img.grayscale(img.copyResize(target, width: 64));

    double scoreFor(img.Image a, img.Image b) {
      final gA = img.grayscale(img.copyResize(a, width: 64));
      if (gA.width != b.width || gA.height != b.height) return 0;
      int diff = 0;
      for (int y = 0; y < b.height; y++) {
        for (int x = 0; x < b.width; x++) {
          final int ra = gA.getPixel(x, y).r.toInt();
          final int rb = b.getPixel(x, y).r.toInt();
          diff += (ra - rb).abs();
        }
      }
      final int maxDiff = 255 * b.width * b.height;
      return 1.0 - (diff / maxDiff);
    }

    if (!mounted) return;
    final visitors = context.read<VisitorProvider>().visitors;
    final withFaces = visitors.where((v) => v.faceImagePath != null).toList();
    final scored = <MapEntry<Visitor, double>>[];
    for (final v in withFaces) {
      final vImg = await loadDecodedImageFromPath(v.faceImagePath!);
      if (vImg == null) continue;
      final s = scoreFor(vImg, ref);
      scored.add(MapEntry(v, s));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    setState(() {
      _matches = scored.where((e) => e.value > 0.80).map((e) => e.key).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Face Identify',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _captureFace,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Capture Face'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                if (_capturedPath != null)
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: _capturedPath!.startsWith('mem:')
                        ? Image.memory(
                            InMemoryImageStore.get(_capturedPath!.substring('mem:'.length))!,
                            fit: BoxFit.cover,
                          )
                        : Image.file(File(_capturedPath!), fit: BoxFit.cover),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Matches', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: _matches.isEmpty
                  ? const Center(child: Text('No matches yet'))
                  : ListView.separated(
                      itemCount: _matches.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final v = _matches[index];
                        return ListTile(
                          leading: v.faceImagePath != null
                              ? Hero(
                                  tag: 'visitor-face-${v.faceImagePath ?? v.fullName}',
                                  child: CircleAvatar(backgroundImage: FileImage(File(v.faceImagePath!))),
                                )
                              : const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(v.fullName),
                          subtitle: Text('${v.company} • ${v.purpose} • Host: ${v.hostName}'),
                          trailing: v.isCheckedOut
                              ? const Icon(Icons.check, color: Colors.green)
                              : TextButton(
                                  onPressed: () => context.read<VisitorProvider>().checkOutVisitor(v),
                                  child: const Text('Check-out'),
                                ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => VisitorDetailScreen(visitor: v),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisitorDetailScreen extends StatelessWidget {
  const VisitorDetailScreen({super.key, required this.visitor});

  final Visitor visitor;

  @override
  Widget build(BuildContext context) {
    final String heroTag = 'visitor-face-${visitor.faceImagePath ?? visitor.fullName}';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visitor Profile',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile Photo', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    AspectRatio(
                      aspectRatio: 1.6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Hero(
                            tag: heroTag,
                            child: InteractiveViewer(
                              minScale: 1.0,
                              maxScale: 4.0,
                                  child: visitor.faceImagePath != null
                                      ? (visitor.faceImagePath!.startsWith('mem:')
                                          ? Image.memory(
                                              InMemoryImageStore.get(visitor.faceImagePath!
                                                      .substring('mem:'.length)) ??
                                                  Uint8List(0),
                                              fit: BoxFit.contain,
                                            )
                                          : Image.file(
                                              File(visitor.faceImagePath!),
                                              fit: BoxFit.contain,
                                            ))
                                  : Container(
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: Icon(Icons.person, size: 64, color: Colors.grey),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Details', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _DetailRow(label: 'Full Name', value: visitor.fullName),
                    _DetailRow(label: 'Company', value: visitor.company),
                    _DetailRow(label: 'Purpose', value: visitor.purpose),
                    _DetailRow(label: 'Host', value: visitor.hostName),
                    _DetailRow(label: 'Phone', value: visitor.phoneNumber),
                    if (visitor.numberPlate != null)
                      _DetailRow(label: 'Number Plate', value: visitor.numberPlate!),
                    _DetailRow(
                      label: 'Check-in',
                      value: DateFormat('MMM d, yyyy HH:mm').format(visitor.checkInTime),
                    ),
                    if (visitor.checkOutTime != null)
                      _DetailRow(
                        label: 'Check-out',
                        value: DateFormat('MMM d, yyyy HH:mm').format(visitor.checkOutTime!),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class NumberPlateDetectionScreen extends StatefulWidget {
  const NumberPlateDetectionScreen({super.key});

  @override
  State<NumberPlateDetectionScreen> createState() => _NumberPlateDetectionScreenState();
}

class _NumberPlateDetectionScreenState extends State<NumberPlateDetectionScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  final TextRecognizer _textRecognizer = TextRecognizer();
  String? _detectedText;
  bool _isProcessing = false;
  bool _isRealTimeMode = false;
  Timer? _realTimeTimer;
  int _detectionCount = 0;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    // Use back camera for number plate detection
    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      back,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _controller = controller;
    _initFuture = controller.initialize();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _realTimeTimer?.cancel();
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  /// Extracts number plate from recognized text using pattern matching
  String? _extractNumberPlate(String recognizedText) {
    // Extract potential number plate (filter for alphanumeric patterns)
    final platePattern = RegExp(r'[A-Z0-9]{2,10}');
    final matches = platePattern.allMatches(recognizedText.toUpperCase());
    final potentialPlates = matches.map((m) => m.group(0)).whereType<String>().toList();
    
    // Find the most likely number plate (usually longer alphanumeric strings)
    String? detectedPlate;
    if (potentialPlates.isNotEmpty) {
      // Sort by length (longer is more likely to be a plate) and take the longest
      potentialPlates.sort((a, b) => b.length.compareTo(a.length));
      detectedPlate = potentialPlates.first;
      
      // Clean up: remove spaces and common OCR errors
      detectedPlate = detectedPlate.replaceAll(RegExp(r'[^A-Z0-9]'), '');
      
      // Filter out very short detections (likely noise)
      if (detectedPlate.length < 3) {
        detectedPlate = null;
      }
    } else {
      // If no pattern match, use the first line of text (often contains the plate)
      final lines = recognizedText.split('\n');
      if (lines.isNotEmpty) {
        final candidate = lines.first.trim().replaceAll(RegExp(r'[^A-Z0-9]'), '').toUpperCase();
        if (candidate.length >= 3) {
          detectedPlate = candidate;
        }
      }
    }
    
    return detectedPlate;
  }

  /// Processes a single frame for number plate detection
  Future<void> _processFrame() async {
    if (_controller == null || _isProcessing) return;
    
    // Ensure camera is initialized
    if (!_controller!.value.isInitialized) {
      try {
        await _initFuture;
        if (!_controller!.value.isInitialized) {
          if (mounted && !_isRealTimeMode) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Camera not ready. Please wait...')),
            );
          }
          return;
        }
      } catch (e) {
        if (mounted && !_isRealTimeMode) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Camera initialization failed: $e')),
          );
        }
        return;
      }
    }
    
    setState(() {
      _isProcessing = true;
    });

    try {
      final file = await _controller!.takePicture();
      
      // Create InputImage from file path
      final inputImage = InputImage.fromFilePath(file.path);

      // Process image with text recognizer
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      if (recognizedText.text.isNotEmpty) {
        final detectedPlate = _extractNumberPlate(recognizedText.text);
        
        if (mounted) {
          setState(() {
            if (detectedPlate != null) {
              _detectedText = detectedPlate;
              _detectionCount++;
            } else if (!_isRealTimeMode) {
              // Only show null in manual mode
              _detectedText = null;
            }
            _isProcessing = false;
          });
        }
      } else {
        if (mounted && !_isRealTimeMode) {
          setState(() {
            _detectedText = null;
            _isProcessing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No text detected. Try again with better lighting.')),
          );
        } else if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
      
      // Clean up temporary file
      try {
        if (!kIsWeb) {
          await File(file.path).delete();
        }
      } catch (_) {
        // Ignore file deletion errors
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        if (!_isRealTimeMode) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error detecting number plate: $e')),
          );
        }
      }
    }
  }

  /// Manual detection (button press)
  Future<void> _detectNumberPlate() async {
    await _processFrame();
  }

  /// Starts real-time detection mode
  void _startRealTimeDetection() {
    if (_isRealTimeMode) return;
    
    setState(() {
      _isRealTimeMode = true;
      _detectionCount = 0;
    });
    
    // Process frames every 1.5 seconds
    _realTimeTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (!_isProcessing && mounted) {
        _processFrame();
      }
    });
  }

  /// Stops real-time detection mode
  void _stopRealTimeDetection() {
    _realTimeTimer?.cancel();
    setState(() {
      _isRealTimeMode = false;
    });
  }

  void _confirmAndReturn() {
    if (_detectedText != null && _detectedText!.isNotEmpty) {
      Navigator.pop(context, _detectedText);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please detect a number plate first')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Number Plate Detection',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
      ),
      body: (_controller == null)
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder(
              future: _initFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Column(
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CameraPreview(_controller!),
                          // Real-time detection indicator
                          if (_isRealTimeMode)
                            Positioned(
                              top: 16,
                              left: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Real-time Detection Active',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (_detectionCount > 0) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        '($_detectionCount detections)',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.white70,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          // Processing overlay
                          if (_isProcessing && !_isRealTimeMode)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(color: Colors.white),
                                    SizedBox(height: 16),
                                    Text(
                                      'Processing...',
                                      style: TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Real-time detected text overlay
                          if (_isRealTimeMode && _detectedText != null)
                            Positioned(
                              bottom: 100,
                              left: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.directions_car, color: Colors.white, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Detected:',
                                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                color: Colors.white,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _detectedText!,
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Detected text banner (manual mode)
                    if (_detectedText != null && !_isRealTimeMode)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: const Color(0xFF10B981),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detected Number Plate:',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _detectedText!,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Real-time mode toggle
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _isRealTimeMode ? _stopRealTimeDetection : _startRealTimeDetection,
                                    icon: Icon(_isRealTimeMode ? Icons.stop_circle : Icons.play_circle),
                                    label: Text(_isRealTimeMode ? 'Stop Real-time' : 'Start Real-time'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isRealTimeMode 
                                          ? const Color(0xFFEF4444)
                                          : const Color(0xFF3B82F6),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _isProcessing || _isRealTimeMode ? null : _detectNumberPlate,
                                    icon: _isProcessing
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                          )
                                        : const Icon(Icons.camera_alt),
                                    label: Text(_isProcessing ? 'Processing...' : 'Manual Detect'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF8B5CF6),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_detectedText != null) ...[
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _confirmAndReturn,
                                  icon: const Icon(Icons.check_circle),
                                  label: const Text('Use This Number Plate'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF22C55E),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
