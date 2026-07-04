import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';

class NumberPlateScreen extends StatefulWidget {
  const NumberPlateScreen({super.key});

  @override
  State<NumberPlateScreen> createState() => _NumberPlateScreenState();
}

class _NumberPlateScreenState extends State<NumberPlateScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  TextRecognizer? _textRecognizer;
  String? _detectedText;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _textRecognizer = TextRecognizer();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      // Dispose existing controller if any
      await _controller?.dispose();
      _controller = null;
      _initFuture = null;
      
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No cameras available on this device.';
          });
        }
        return;
      }
      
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
      _initFuture = controller.initialize().then((_) {
        if (mounted) {
          setState(() {
            _errorMessage = null; // Clear any previous errors
          });
        }
      }).catchError((error) {
        if (mounted) {
          String errorMsg = 'Failed to initialize camera: $error';
          // Check for MissingPluginException
          if (error.toString().contains('MissingPluginException')) {
            errorMsg = 'Camera plugin not registered. Please rebuild the app completely (not hot reload).\n\nError: $error';
          }
          setState(() {
            _errorMessage = errorMsg;
          });
        }
      });
      if (mounted) setState(() {});
    } on MissingPluginException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Camera plugin not registered. Please:\n1. Stop the app completely\n2. Run: flutter clean\n3. Run: flutter pub get\n4. Rebuild and run the app\n\nError: $e';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error accessing camera: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer?.close();
    _textRecognizer = null;
    super.dispose();
  }

  Future<void> _detectNumberPlate() async {
    if (_controller == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera not available.')),
        );
      }
      return;
    }
    
    if (_isProcessing) return;
    
    // Ensure camera is initialized
    if (!_controller!.value.isInitialized) {
      try {
        if (_initFuture != null) {
          await _initFuture;
        }
        if (!_controller!.value.isInitialized) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Camera not ready. Please wait...')),
            );
          }
          return;
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Camera initialization failed: $e')),
          );
        }
        return;
      }
    }
    
    setState(() {
      _isProcessing = true;
      _detectedText = null;
    });

    try {
      // Take picture
      final file = await _controller!.takePicture();
      
      // Create InputImage from file path
      final inputImage = InputImage.fromFilePath(file.path);
      
      // Ensure text recognizer is available
      if (_textRecognizer == null) {
        _textRecognizer = TextRecognizer();
      }
      
      // Process image with text recognizer
      final recognizedText = await _textRecognizer!.processImage(inputImage);
      
      if (recognizedText.text.isNotEmpty) {
        final platePattern = RegExp(r'[A-Z0-9]{2,10}');
        final matches = platePattern.allMatches(recognizedText.text.toUpperCase());
        final potentialPlates = matches.map((m) => m.group(0)).whereType<String>().toList();
        
        String? detectedPlate;
        if (potentialPlates.isNotEmpty) {
          potentialPlates.sort((a, b) => b.length.compareTo(a.length));
          detectedPlate = potentialPlates.first;
          detectedPlate = detectedPlate.replaceAll(RegExp(r'[^A-Z0-9]'), '');
        } else {
          final lines = recognizedText.text.split('\n');
          if (lines.isNotEmpty) {
            detectedPlate = lines.first.trim().replaceAll(RegExp(r'[^A-Z0-9]'), '').toUpperCase();
          }
        }
        
        if (mounted) {
          setState(() {
            _detectedText = detectedPlate ?? recognizedText.text.trim();
            _isProcessing = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _detectedText = null;
            _isProcessing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No text detected. Try again with better lighting.')),
          );
        }
      }
      
      // Clean up temporary file
      try {
        await File(file.path).delete();
      } catch (_) {
        // Ignore file deletion errors
      }
    } on MissingPluginException catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera plugin error. Please rebuild the app completely.'),
            duration: Duration(seconds: 5),
          ),
        );
      }
      debugPrint('MissingPluginException: $e');
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        String errorMsg = 'Error detecting number plate: $e';
        if (e.toString().contains('MissingPluginException')) {
          errorMsg = 'Camera plugin not registered. Please rebuild the app completely.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      // Log the full error for debugging
      debugPrint('Number plate detection error: $e');
      debugPrint('Stack trace: $stackTrace');
    }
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

  void _resetDetection() {
    setState(() {
      _detectedText = null;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show error message if camera initialization failed
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Number Plate Detection'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                      _controller = null;
                      _initFuture = null;
                    });
                    _initCamera();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    if (_controller == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Number Plate Detection'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Number Plate Detection'),
      ),
      body: FutureBuilder(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${snapshot.error}',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _controller = null;
                          _initFuture = null;
                        });
                        _initCamera();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          
          final isReady = _controller != null && _controller!.value.isInitialized;
          return Column(
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (isReady) CameraPreview(_controller!) else const Center(child: CircularProgressIndicator()),
                          if (_isProcessing)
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
                        ],
                      ),
                    ),
                    if (_detectedText != null)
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
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: (_isProcessing || (_controller != null && !_controller!.value.isInitialized)) 
                                    ? null 
                                    : _detectNumberPlate,
                                icon: _isProcessing
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.camera_alt),
                                label: Text(
                                  _isProcessing 
                                      ? 'Processing...' 
                                      : (_controller != null && !_controller!.value.isInitialized)
                                          ? 'Initializing...'
                                          : 'Detect Number Plate'
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF8B5CF6),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            if (_detectedText != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _resetDetection,
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Scan Again'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF8B5CF6),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: _confirmAndReturn,
                                      icon: const Icon(Icons.check_circle),
                                      label: const Text('Use This'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(0xFF22C55E),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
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
