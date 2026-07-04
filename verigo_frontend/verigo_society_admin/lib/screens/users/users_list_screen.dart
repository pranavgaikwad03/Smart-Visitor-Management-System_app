import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import 'create_user_screen.dart';
import 'create_admin_screen.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  String? _selectedRole;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final users = _selectedRole == null
        ? userProvider.users
        : userProvider.filteredUsers;

    return Scaffold(
      body: Column(
        children: [
          // Header with filters
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Users Management',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                // Role filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedRole,
                      hint: const Text('All Roles'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All Roles')),
                        const DropdownMenuItem(value: 'RESIDENT', child: Text('Residents')),
                        const DropdownMenuItem(value: 'GUARD', child: Text('Guards')),
                        const DropdownMenuItem(value: 'ADMIN', child: Text('Admins')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedRole = value;
                          userProvider.setFilterRole(value);
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Add buttons
                PopupMenuButton<String>(
                  icon: const Icon(Icons.add),
                  tooltip: 'Add User',
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'resident',
                      child: Row(
                        children: [
                          Icon(Icons.home, size: 20),
                          SizedBox(width: 8),
                          Text('Add Resident'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'guard',
                      child: Row(
                        children: [
                          Icon(Icons.security, size: 20),
                          SizedBox(width: 8),
                          Text('Add Guard'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'admin',
                      child: Row(
                        children: [
                          Icon(Icons.admin_panel_settings, size: 20),
                          SizedBox(width: 8),
                          Text('Add Admin'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'admin') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateAdminScreen(),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateUserScreen(
                            defaultRole: value == 'resident' ? 'RESIDENT' : 'GUARD',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          // Users list
          Expanded(
            child: userProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No users found',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedRole == null
                                  ? 'Add your first user to get started'
                                  : 'No ${_selectedRole?.toLowerCase()}s found',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: users.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getRoleColor(user.role).withOpacity(0.2),
                              child: Icon(
                                _getRoleIcon(user.role),
                                color: _getRoleColor(user.role),
                              ),
                            ),
                            title: Text(
                              user.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user.email),
                                if (user.role == 'RESIDENT' && user.apartmentNumber != null)
                                  Text(
                                    'Apt: ${user.apartmentNumber}${user.buildingName != null ? ', ${user.buildingName}' : ''}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                                if (user.role == 'GUARD' && user.badgeId != null)
                                  Text(
                                    'Badge: ${user.badgeId}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                                Text(
                                  'Joined: ${user.createdAt != null ? DateFormat('MMM d, yyyy').format(user.createdAt!) : '—'}',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: user.status == 'PENDING'
                                        ? Colors.orange.withOpacity(0.2)
                                        : _getRoleColor(user.role).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    user.status,
                                    style: TextStyle(
                                      color: user.status == 'PENDING'
                                          ? Colors.orange.shade800
                                          : _getRoleColor(user.role),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(user.role).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    user.role,
                                    style: TextStyle(
                                      color: _getRoleColor(user.role),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  itemBuilder: (context) => [
                                    if (user.status == 'PENDING' && user.role == 'GUARD')
                                      const PopupMenuItem(
                                        value: 'approve',
                                        child: Row(
                                          children: [
                                            Icon(Icons.check_circle, size: 20, color: Colors.green),
                                            SizedBox(width: 8),
                                            Text('Approve (allow login)'),
                                          ],
                                        ),
                                      ),
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                  onSelected: (value) async {
                                    if (value == 'approve') {
                                      final success = await userProvider.updateUserStatus(user.id, 'ACTIVE');
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(success
                                                ? '${user.fullName} can now log in as guard.'
                                                : 'Failed to approve user'),
                                            backgroundColor: success ? Colors.green : Colors.red,
                                          ),
                                        );
                                      }
                                    } else if (value == 'delete') {
                                      _showDeleteDialog(context, userProvider, user);
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'RESIDENT':
        return Colors.blue;
      case 'GUARD':
        return Colors.green;
      case 'ADMIN':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'RESIDENT':
        return Icons.home;
      case 'GUARD':
        return Icons.security;
      case 'ADMIN':
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }

  void _showDeleteDialog(BuildContext context, UserProvider userProvider, user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.fullName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await userProvider.deleteUser(user.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'User deleted successfully' : 'Failed to delete user'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
