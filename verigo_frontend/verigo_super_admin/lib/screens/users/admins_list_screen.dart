import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../providers/society_provider.dart';

class AdminsListScreen extends StatefulWidget {
  const AdminsListScreen({super.key});

  @override
  State<AdminsListScreen> createState() => _AdminsListScreenState();
}

class _AdminsListScreenState extends State<AdminsListScreen> {
  String? _filterSocietyId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadAdmins();
      context.read<SocietyProvider>().loadSocieties();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final societyProvider = context.watch<SocietyProvider>();
    
    final displayedAdmins = _filterSocietyId == null
        ? userProvider.admins
        : userProvider.admins.where((a) => a.societyId == _filterSocietyId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admins'),
        actions: [
          // Filter dropdown
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DropdownButton<String>(
              value: _filterSocietyId,
              hint: const Text('All Societies'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Societies'),
                ),
                ...societyProvider.societies.map((society) {
                  return DropdownMenuItem(
                    value: society.id,
                    child: Text(society.name),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() => _filterSocietyId = value);
                userProvider.setSelectedSociety(value);
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              userProvider.loadAdmins();
            },
          ),
        ],
      ),
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : displayedAdmins.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No admins yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create an admin for a society',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: displayedAdmins.length,
                  itemBuilder: (context, index) {
                    final admin = displayedAdmins[index];
                    final society = societyProvider.societies.firstWhere(
                      (s) => s.id == admin.societyId,
                      orElse: () => societyProvider.societies.first,
                    );
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: admin.isSocietyAdmin
                              ? Colors.purple.shade50
                              : Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            admin.isSocietyAdmin ? Icons.admin_panel_settings : Icons.person,
                            color: admin.isSocietyAdmin
                                ? Colors.purple.shade700
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          admin.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(admin.email),
                            Text('Society: ${society.name}'),
                            if (admin.isSocietyAdmin)
                              const Text('Society Admin', style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
                            Text('Created: ${admin.createdAt != null ? DateFormat('MMM d, yyyy').format(admin.createdAt!) : '—'}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(admin.status),
                              backgroundColor: admin.status == 'ACTIVE'
                                  ? Colors.green.shade50
                                  : Colors.grey.shade200,
                              labelStyle: TextStyle(
                                color: admin.status == 'ACTIVE'
                                    ? Colors.green.shade700
                                    : Colors.grey.shade700,
                                fontSize: 12,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Admin'),
                                    content: Text('Are you sure you want to delete ${admin.fullName}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true && mounted) {
                                  await userProvider.deleteAdmin(admin.id);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Admin deleted')),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}
