import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/visitor_provider.dart';

class VisitorsListScreen extends StatefulWidget {
  const VisitorsListScreen({super.key});

  @override
  State<VisitorsListScreen> createState() => _VisitorsListScreenState();
}

class _VisitorsListScreenState extends State<VisitorsListScreen> {
  String? _filterStatus; // 'all', 'active', 'checked_out'

  @override
  Widget build(BuildContext context) {
    final visitorProvider = context.watch<VisitorProvider>();
    final visitors = _getFilteredVisitors(visitorProvider.visitors);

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
                    'Visitors Management',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                // Status filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _filterStatus,
                      hint: const Text('All Visitors'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All Visitors')),
                        DropdownMenuItem(value: 'active', child: Text('Active Only')),
                        DropdownMenuItem(value: 'checked_out', child: Text('Checked Out')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _filterStatus = value;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Stats bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.grey.shade50,
            child: Row(
              children: [
                _StatBadge(
                  label: 'Total',
                  value: visitorProvider.visitors.length.toString(),
                  color: Colors.blue,
                ),
                const SizedBox(width: 16),
                _StatBadge(
                  label: 'Active',
                  value: visitorProvider.activeVisitors.length.toString(),
                  color: Colors.green,
                ),
                const SizedBox(width: 16),
                _StatBadge(
                  label: 'Checked Out',
                  value: (visitorProvider.visitors.length - visitorProvider.activeVisitors.length).toString(),
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          // Visitors list
          Expanded(
            child: visitorProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : visitors.isEmpty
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
                              'No visitors found',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: visitors.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final visitor = visitors[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: visitor.isCheckedOut
                                  ? Colors.grey.shade300
                                  : Colors.green.shade100,
                              child: Icon(
                                visitor.isCheckedOut ? Icons.check_circle : Icons.person,
                                color: visitor.isCheckedOut ? Colors.grey : Colors.green,
                              ),
                            ),
                            title: Text(
                              visitor.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${visitor.company} • ${visitor.purpose}'),
                                Text(
                                  'Host: ${visitor.hostName}',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                                if (visitor.numberPlate != null)
                                  Text(
                                    'Plate: ${visitor.numberPlate}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                                Text(
                                  visitor.isCheckedOut
                                      ? 'Out: ${DateFormat('MMM d, HH:mm').format(visitor.checkOutTime!)}'
                                      : 'In: ${DateFormat('MMM d, HH:mm').format(visitor.checkInTime)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: visitor.isCheckedOut ? Colors.grey.shade600 : Colors.green.shade700,
                                    fontWeight: visitor.isCheckedOut ? FontWeight.normal : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            trailing: visitor.isCheckedOut
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Checked Out',
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade100,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Active',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert),
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'checkout',
                                            child: Text('Check Out'),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete', style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                        onSelected: (value) {
                                          if (value == 'checkout') {
                                            _checkOutVisitor(context, visitorProvider, visitor);
                                          } else if (value == 'delete') {
                                            _showDeleteDialog(context, visitorProvider, visitor);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                            onTap: () {
                              _showVisitorDetails(context, visitor);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  List<dynamic> _getFilteredVisitors(List<dynamic> visitors) {
    if (_filterStatus == null) return visitors;
    if (_filterStatus == 'active') {
      return visitors.where((v) => !v.isCheckedOut).toList();
    }
    if (_filterStatus == 'checked_out') {
      return visitors.where((v) => v.isCheckedOut).toList();
    }
    return visitors;
  }

  void _showVisitorDetails(BuildContext context, visitor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(visitor.fullName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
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
        actions: [
          if (!visitor.isCheckedOut)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _checkOutVisitor(context, context.read<VisitorProvider>(), visitor);
              },
              child: const Text('Check Out'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _checkOutVisitor(BuildContext context, VisitorProvider visitorProvider, visitor) {
    visitorProvider.checkOutVisitor(visitor.id).then((success) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Visitor checked out successfully' : 'Failed to check out visitor'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    });
  }

  void _showDeleteDialog(BuildContext context, VisitorProvider visitorProvider, visitor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Visitor'),
        content: Text('Are you sure you want to delete ${visitor.fullName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await visitorProvider.deleteVisitor(visitor.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Visitor deleted successfully' : 'Failed to delete visitor'),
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

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
