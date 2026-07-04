import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';

class FaceCaptureScreen extends StatefulWidget {
  const FaceCaptureScreen({super.key});

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No cameras available on this device.';
          });
        }
        return;
      }
      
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
      _initFuture = controller.initialize().then((_) {
        if (mounted) setState(() {});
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
    super.dispose();
  }

  Future<void> _capture() async {
    if (_controller == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera not available.')),
        );
      }
      return;
    }
    
    if (!_controller!.value.isInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera not ready. Please wait...')),
        );
      }
      return;
    }
    
    try {
      // Ensure initialization is complete
      if (_initFuture != null) {
        await _initFuture;
      }
      
      if (!_controller!.value.isInitialized) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera initialization failed. Please try again.')),
          );
        }
        return;
      }
      
      // Take picture
      final file = await _controller!.takePicture();
      
      // Read image bytes
      final xBytes = await file.readAsBytes();
      if (xBytes.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to capture image. Please try again.')),
          );
        }
        return;
      }
      
      // Decode image
      final decoded = img.decodeImage(xBytes);
      if (decoded == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to process image. Please try again.')),
          );
        }
        return;
      }
      
      // Resize and encode
      final resized = img.copyResize(decoded, width: 256);
      final jpg = img.encodeJpg(resized, quality: 85);
      
      // Save to file
      final dir = await getApplicationDocumentsDirectory();
      final outPath = '${dir.path}/face_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(outPath).writeAsBytes(jpg);
      
      if (mounted) {
        Navigator.pop(context, outPath);
      }
    } on MissingPluginException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera plugin error. Please rebuild the app completely.'),
            duration: Duration(seconds: 5),
          ),
        );
        setState(() {
          _errorMessage = 'Camera plugin not registered. Please:\n1. Stop the app completely\n2. Run: flutter clean\n3. Run: flutter pub get\n4. Rebuild and run the app\n\nError: $e';
        });
      }
      debugPrint('MissingPluginException: $e');
    } catch (e, stackTrace) {
      if (mounted) {
        String errorMsg = 'Error capturing image: $e';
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
      debugPrint('Camera capture error: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show error message if camera initialization failed
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Capture Face'),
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
          title: const Text('Capture Face'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Face'),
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
                child: isReady 
                    ? CameraPreview(_controller!)
                    : const Center(child: CircularProgressIndicator()),
              ),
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
