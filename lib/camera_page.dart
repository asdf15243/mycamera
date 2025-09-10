// lib/camera_page.dart

import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img; // 👈 for mirroring
import 'camera_controls.dart';
import 'image_review_overlay.dart';
import 'utils.dart';
import 'package:flutter/services.dart';


class CameraPage extends StatefulWidget {
  const CameraPage({super.key});
  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  List<CameraDescription> _cameras = [];
  int _selectedCamera = 0;
  FlashMode _flashMode = FlashMode.auto;
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _baseZoom = 1.0;
  XFile? _capturedImage;
  bool _isReviewMode = false;
  static const MethodChannel _volumeChannel = MethodChannel('volume_button_channel');


  @override
  void initState() {
    super.initState();
    _initializeCamera();

    _volumeChannel.setMethodCallHandler((call) async {
      if (call.method == "volumeButtonPressed") {
        if (!_isReviewMode) {
          _captureImage();
        }
      }
    });
  }


  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      debugPrint("No cameras found!");
      return;
    }
    await _selectCamera(0);
  }

  Future<void> _selectCamera(int cameraIndex) async {
    if (!mounted) return;
    setState(() {
      _selectedCamera = cameraIndex;
    });

    _controller = CameraController(
      _cameras[_selectedCamera],
      ResolutionPreset.max,
      enableAudio: false,
    );

    _initializeControllerFuture = _controller.initialize().then((_) async {
      _minZoom = await _controller.getMinZoomLevel();
      _maxZoom = await _controller.getMaxZoomLevel();
      if (mounted) setState(() {});
    }).catchError((Object e) {
      if (e is CameraException) {
        debugPrint('Error initializing camera: ${e.code}\n${e.description}');
      }
    });

    if (mounted) {
      setState(() {});
    }
  }

  void _handleKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.audioVolumeUp ||
          event.logicalKey == LogicalKeyboardKey.audioVolumeDown) {
        if (!_isReviewMode) {
          _captureImage();
        }
      }
    }
  }

  void _switchCamera() {
    if (_cameras.length < 2) return;
    final newIndex = (_selectedCamera + 1) % _cameras.length;
    _selectCamera(newIndex);
  }

  void _toggleFlash() {
    setState(() {
      if (_flashMode == FlashMode.auto) {
        _flashMode = FlashMode.always;
      } else if (_flashMode == FlashMode.always) {
        _flashMode = FlashMode.off;
      } else {
        _flashMode = FlashMode.auto;
      }
    });
    _controller.setFlashMode(_flashMode);
  }

  Future<void> _captureImage() async {
    try {
      await _initializeControllerFuture;
      final rawImage = await _controller.takePicture();
      final file = File(rawImage.path);

      // 👇 Mirror if front camera
      if (_cameras[_selectedCamera].lensDirection ==
          CameraLensDirection.front) {
        final bytes = await file.readAsBytes();
        final decoded = img.decodeImage(bytes);
        if (decoded != null) {
          final flipped = img.flipHorizontal(decoded);
          await file.writeAsBytes(img.encodeJpg(flipped));
        }
      }

      if (!mounted) return;
      setState(() {
        _capturedImage = rawImage;
        _isReviewMode = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _onSelect() async {
    if (_capturedImage != null) {
      await saveToGallery(_capturedImage!.path);
    }
    _resetToCamera();
  }

  void _onReject() {
    _resetToCamera();
  }

  void _resetToCamera() {
    setState(() {
      _capturedImage = null;
      _isReviewMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: _handleKeyEvent,
      autofocus: true,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FutureBuilder<void>(
          future: _initializeControllerFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return GestureDetector(
                onScaleStart: (details) {
                  _baseZoom = _currentZoom; // remember where zoom started
                },
                onScaleUpdate: (details) async {
                  // calculate zoom based only on gesture scale
                  double newZoom = (_baseZoom * details.scale)
                      .clamp(_minZoom, _maxZoom);

                  // round a little to avoid “extra zoom” jitter
                  newZoom = double.parse(newZoom.toStringAsFixed(2));

                  if (newZoom != _currentZoom) {
                    setState(() {
                      _currentZoom = newZoom;
                    });
                    await _controller.setZoomLevel(_currentZoom);
                  }
                },

                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: 1 / _controller.value.aspectRatio,
                        child: _cameras[_selectedCamera].lensDirection ==
                            CameraLensDirection.front
                            ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi),
                          child: CameraPreview(_controller),
                        )
                            : CameraPreview(_controller),
                      ),
                    ),
                    if (_isReviewMode && _capturedImage != null)
                      ImageReviewOverlay(
                        imagePath: _capturedImage!.path,
                        onSelect: _onSelect,
                        onReject: _onReject,
                      ),
                    if (!_isReviewMode)
                      CameraControls(
                        onCapture: _captureImage,
                        onSwitchCamera: _switchCamera,
                        onToggleFlash: _toggleFlash,
                        flashMode: _flashMode,
                      ),
                  ],
                ),
              );
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
