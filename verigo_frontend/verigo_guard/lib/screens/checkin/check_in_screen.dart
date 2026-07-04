import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/visitor_provider.dart';
import 'face_capture_screen.dart';
import 'number_plate_screen.dart';

class CheckInScreen extends StatefulWidget {
  final String? preFilledFaceImage;
  final String? preFilledNumberPlate;

  const CheckInScreen({
    super.key,
    this.preFilledFaceImage,
    this.preFilledNumberPlate,
  });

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
  void initState() {
    super.initState();
    // Pre-fill data if provided
    if (widget.preFilledFaceImage != null) {
      _faceImagePath = widget.preFilledFaceImage;
    }
    if (widget.preFilledNumberPlate != null) {
      _numberPlate = widget.preFilledNumberPlate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitor Check-in'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                validatorMsg: 'Enter full name',
              ),
              _buildTextField(
                controller: _companyController,
                label: 'Company',
                validatorMsg: 'Enter company',
              ),
              _buildTextField(
                controller: _purposeController,
                label: 'Purpose',
                validatorMsg: 'Enter purpose of visit',
              ),
              _buildTextField(
                controller: _hostNameController,
                label: 'Host Name',
                validatorMsg: 'Enter host name',
              ),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                validatorMsg: 'Enter phone number',
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    final plate = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NumberPlateScreen()),
                    ) as String?;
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
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final auth = context.read<AuthProvider>();
                      final societyId = auth.societyId ?? '';
                      if (societyId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Guard not assigned to a society. Contact admin.')),
                        );
                        return;
                      }
                      final visitor = Visitor(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        fullName: _fullNameController.text.trim(),
                        company: _companyController.text.trim(),
                        purpose: _purposeController.text.trim(),
                        hostName: _hostNameController.text.trim(),
                        phoneNumber: _phoneController.text.trim(),
                        checkInTime: DateTime.now(),
                        faceImagePath: _faceImagePath,
                        numberPlate: _numberPlate,
                        societyId: societyId,
                      );
                      await context.read<VisitorProvider>().addVisitor(
                            visitor,
                            societyId: societyId,
                            residentId: null,
                          );
                      
                      // Reset form after successful check-in
                      _formKey.currentState!.reset();
                      _fullNameController.clear();
                      _companyController.clear();
                      _purposeController.clear();
                      _hostNameController.clear();
                      _phoneController.clear();
                      setState(() {
                        _faceImagePath = null;
                        _numberPlate = null;
                      });
                      
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Visitor checked in')),
                      );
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
                    final path = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const FaceCaptureScreen()),
                    ) as String?;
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
