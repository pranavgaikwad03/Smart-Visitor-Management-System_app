import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/visitor_provider.dart';
import 'face_capture_screen.dart';
import 'number_plate_screen.dart';
import 'check_in_screen.dart';

class IdentifyVisitorScreen extends StatefulWidget {
  const IdentifyVisitorScreen({super.key});

  @override
  State<IdentifyVisitorScreen> createState() => _IdentifyVisitorScreenState();
}

class _IdentifyVisitorScreenState extends State<IdentifyVisitorScreen> {
  String? _faceImagePath;
  String? _numberPlate;
  bool _isIdentifying = false;

  Future<void> _identifyVisitor() async {
    if (_faceImagePath == null && _numberPlate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please capture face image or scan number plate'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isIdentifying = true;
    });

    // Simulate a small delay for better UX
    await Future.delayed(const Duration(milliseconds: 500));

    final visitorProvider = context.read<VisitorProvider>();
    Visitor? matchedVisitor;

    // Try to match by number plate first (more reliable)
    if (_numberPlate != null && _numberPlate!.isNotEmpty) {
      matchedVisitor = visitorProvider.findVisitorByNumberPlate(_numberPlate!);
    }

    // If not found by number plate, try face image
    if (matchedVisitor == null && _faceImagePath != null) {
      matchedVisitor = visitorProvider.findVisitorByFaceImage(_faceImagePath!);
    }

    setState(() {
      _isIdentifying = false;
    });

    if (matchedVisitor != null) {
      // Show success dialog with visitor info
      _showVisitorFoundDialog(matchedVisitor);
    } else {
      // Show not found dialog with option to register
      _showVisitorNotFoundDialog();
    }
  }

  void _showVisitorFoundDialog(Visitor visitor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 8),
            const Text('Visitor Identified'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Name', visitor.fullName),
            _buildInfoRow('Company', visitor.company),
            _buildInfoRow('Phone', visitor.phoneNumber),
            _buildInfoRow('Host', visitor.hostName),
            if (visitor.numberPlate != null)
              _buildInfoRow('Number Plate', visitor.numberPlate!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _checkInIdentifiedVisitor(visitor);
            },
            icon: const Icon(Icons.check_circle),
            label: const Text('Check-in'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showVisitorNotFoundDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.person_off, color: Colors.orange, size: 28),
            const SizedBox(width: 8),
            const Text('Visitor Not Found'),
          ],
        ),
        content: const Text(
          'This visitor is not registered in the system. Would you like to register them now?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              // Navigate to check-in screen with pre-filled data
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckInScreen(
                    preFilledFaceImage: _faceImagePath,
                    preFilledNumberPlate: _numberPlate,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Register Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _checkInIdentifiedVisitor(Visitor visitor) {
    // Create a new check-in entry with the identified visitor's info
    final newVisitor = Visitor(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: visitor.fullName,
      company: visitor.company,
      purpose: visitor.purpose, // Use previous purpose or allow edit
      hostName: visitor.hostName,
      phoneNumber: visitor.phoneNumber,
      checkInTime: DateTime.now(),
      faceImagePath: _faceImagePath ?? visitor.faceImagePath,
      numberPlate: _numberPlate ?? visitor.numberPlate,
    );

    final societyId = context.read<AuthProvider>().societyId ?? '';
    context.read<VisitorProvider>().addVisitor(
      newVisitor,
      societyId: societyId,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${visitor.fullName} checked in successfully'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Identify Visitor'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFFF0F9FF),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(
                      Icons.face_retouching_natural,
                      size: 48,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Identify Visitor',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Capture face image or scan number plate to identify a registered visitor',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Face Image Capture
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _faceImagePath != null
                      ? const Color(0xFF22C55E)
                      : const Color(0xFFE5E7EB),
                  child: Icon(
                    _faceImagePath != null ? Icons.check : Icons.face,
                    color: _faceImagePath != null ? Colors.white : Colors.grey,
                  ),
                ),
                title: Text(
                  _faceImagePath != null ? 'Face Captured' : 'Capture Face',
                  style: TextStyle(
                    fontWeight: _faceImagePath != null
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  _faceImagePath != null
                      ? 'Face image ready for identification'
                      : 'Optional - Capture visitor\'s face',
                ),
                trailing: _faceImagePath != null
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _faceImagePath = null;
                          });
                        },
                      )
                    : const Icon(Icons.chevron_right),
                onTap: () async {
                  final path = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FaceCaptureScreen(),
                    ),
                  ) as String?;
                  if (path != null) {
                    setState(() {
                      _faceImagePath = path;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            
            // Number Plate Scan
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _numberPlate != null
                      ? const Color(0xFF22C55E)
                      : const Color(0xFFE5E7EB),
                  child: Icon(
                    _numberPlate != null ? Icons.check : Icons.directions_car,
                    color: _numberPlate != null ? Colors.white : Colors.grey,
                  ),
                ),
                title: Text(
                  _numberPlate != null
                      ? 'Plate: $_numberPlate'
                      : 'Scan Number Plate',
                  style: TextStyle(
                    fontWeight: _numberPlate != null
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  _numberPlate != null
                      ? 'Number plate ready for identification'
                      : 'Optional - Scan vehicle number plate',
                ),
                trailing: _numberPlate != null
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _numberPlate = null;
                          });
                        },
                      )
                    : const Icon(Icons.chevron_right),
                onTap: () async {
                  final plate = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NumberPlateScreen(),
                    ),
                  ) as String?;
                  if (plate != null) {
                    setState(() {
                      _numberPlate = plate;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            
            // Identify Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_isIdentifying ||
                        (_faceImagePath == null && _numberPlate == null))
                    ? null
                    : _identifyVisitor,
                icon: _isIdentifying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.search),
                label: Text(_isIdentifying ? 'Identifying...' : 'Identify Visitor'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
