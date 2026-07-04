import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';

class CreateUserScreen extends StatefulWidget {
  final String defaultRole;

  const CreateUserScreen({
    super.key,
    this.defaultRole = 'RESIDENT',
  });

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _buildingController = TextEditingController();
  final _badgeIdController = TextEditingController();
  
  String _selectedRole = 'RESIDENT';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.defaultRole;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _apartmentController.dispose();
    _buildingController.dispose();
    _badgeIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedRole == 'RESIDENT'
              ? 'Add Resident'
              : _selectedRole == 'GUARD'
                  ? 'Add Guard'
                  : 'Add User',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Role selector
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Role',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'RESIDENT',
                            label: Text('Resident'),
                            icon: Icon(Icons.home),
                          ),
                          ButtonSegment(
                            value: 'GUARD',
                            label: Text('Guard'),
                            icon: Icon(Icons.security),
                          ),
                        ],
                        selected: {_selectedRole},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() {
                            _selectedRole = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Basic Information
              Text(
                'Basic Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  hintText: 'user@example.com',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'John Doe',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Full name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  hintText: '+1234567890',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone number is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Role-specific fields
              if (_selectedRole == 'RESIDENT') ...[
                Text(
                  'Resident Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _apartmentController,
                  decoration: const InputDecoration(
                    labelText: 'Apartment Number',
                    hintText: 'A-101',
                    prefixIcon: Icon(Icons.door_front_door),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _buildingController,
                  decoration: const InputDecoration(
                    labelText: 'Building Name',
                    hintText: 'Building A',
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
              ] else if (_selectedRole == 'GUARD') ...[
                Text(
                  'Guard Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _badgeIdController,
                  decoration: const InputDecoration(
                    labelText: 'Badge ID',
                    hintText: 'G-001',
                    prefixIcon: Icon(Icons.badge),
                  ),
                ),
              ],
              const SizedBox(height: 32),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : () => _createUser(context, authProvider, userProvider),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'Create User',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createUser(
    BuildContext context,
    AuthProvider authProvider,
    UserProvider userProvider,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    if (authProvider.societyId == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Society ID not found')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);
    // For guard/resident, generate a password so credentials can be shared immediately.
    final shouldGeneratePassword = _selectedRole == 'GUARD' || _selectedRole == 'RESIDENT';
    final generatedPassword = shouldGeneratePassword ? _generateRandomPassword() : null;
    final success = await userProvider.createUser(
      email: _emailController.text.trim(),
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      role: _selectedRole,
      societyId: authProvider.societyId!,
      apartmentNumber: _apartmentController.text.trim().isEmpty
          ? null
          : _apartmentController.text.trim(),
      buildingName: _buildingController.text.trim().isEmpty
          ? null
          : _buildingController.text.trim(),
      badgeId: _badgeIdController.text.trim().isEmpty
          ? null
          : _badgeIdController.text.trim(),
      password: generatedPassword,
    );

    setState(() => _isLoading = false);

    if (context.mounted) {
      if (success) {
        if (generatedPassword != null && shouldGeneratePassword) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${_selectedRole == 'RESIDENT' ? 'Resident' : 'Guard'} created.\nUsername: ${_emailController.text.trim()}\nPassword: $generatedPassword',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 6),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create user'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _generateRandomPassword({int length = 10}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789@#';
    final rand = Random.secure();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
