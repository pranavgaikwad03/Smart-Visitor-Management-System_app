import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/visitor_provider.dart';
import '../users/users_list_screen.dart';
import '../users/create_user_screen.dart';
import '../users/create_admin_screen.dart';
import '../visitors/visitors_list_screen.dart';

class SocietyAdminDashboard extends StatefulWidget {
  const SocietyAdminDashboard({super.key});

  @override
  State<SocietyAdminDashboard> createState() => _SocietyAdminDashboardState();
}

class _SocietyAdminDashboardState extends State<SocietyAdminDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userProvider = context.read<UserProvider>();
      final visitorProvider = context.read<VisitorProvider>();
      
      if (authProvider.societyId != null) {
        userProvider.loadUsers(authProvider.societyId!);
        visitorProvider.loadVisitors(authProvider.societyId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final visitorProvider = context.watch<VisitorProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('VeriGo Society Admin'),
            if (user?['societyName'] != null)
              Text(
                user!['societyName'],
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.business, size: 16, color: Theme.of(context).colorScheme.onPrimaryContainer),
                const SizedBox(width: 6),
                Text(
                  'Society Admin',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Text('Profile'),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Text('Society Settings'),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
            onSelected: (value) {
              if (value == 'logout') {
                authProvider.logout();
              }
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar Navigation
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people_outlined),
                selectedIcon: Icon(Icons.people),
                label: Text('Users'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outlined),
                selectedIcon: Icon(Icons.person),
                label: Text('Visitors'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          // Main Content
          Expanded(
            child: _selectedIndex == 0
                ? _buildDashboardContent(context, userProvider, visitorProvider, user)
                : _selectedIndex == 1
                    ? const UsersListScreen()
                    : const VisitorsListScreen(),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    UserProvider userProvider,
    VisitorProvider visitorProvider,
    Map<String, dynamic>? user,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${user?['fullName'] ?? 'Society Admin'}!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage your society: ${user?['societyName'] ?? 'Your Society'}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Stats section
          Text(
            'Society Overview',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Residents',
                  value: userProvider.residents.length.toString(),
                  icon: Icons.home,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  label: 'Guards',
                  value: userProvider.guards.length.toString(),
                  icon: Icons.security,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  label: 'Admins',
                  value: userProvider.admins.length.toString(),
                  icon: Icons.admin_panel_settings,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  label: 'Active Visitors',
                  value: visitorProvider.activeVisitors.length.toString(),
                  icon: Icons.people,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateUserScreen(defaultRole: 'RESIDENT'),
                    ),
                  ).then((_) {
                    // Refresh users list when returning
                    final authProvider = context.read<AuthProvider>();
                    final userProvider = context.read<UserProvider>();
                    if (authProvider.societyId != null) {
                      userProvider.loadUsers(authProvider.societyId!);
                    }
                  });
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Add Resident'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateUserScreen(defaultRole: 'GUARD'),
                    ),
                  ).then((_) {
                    // Refresh users list when returning
                    final authProvider = context.read<AuthProvider>();
                    final userProvider = context.read<UserProvider>();
                    if (authProvider.societyId != null) {
                      userProvider.loadUsers(authProvider.societyId!);
                    }
                  });
                },
                icon: const Icon(Icons.security),
                label: const Text('Add Guard'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateAdminScreen(),
                    ),
                  ).then((_) {
                    // Refresh users list when returning
                    final authProvider = context.read<AuthProvider>();
                    final userProvider = context.read<UserProvider>();
                    if (authProvider.societyId != null) {
                      userProvider.loadUsers(authProvider.societyId!);
                    }
                  });
                },
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text('Add Admin'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
