// lib/camera_controls.dart

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraControls extends StatelessWidget {
  final VoidCallback onCapture;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleFlash;
  final FlashMode flashMode;

  const CameraControls({
    super.key,
    required this.onCapture,
    required this.onSwitchCamera,
    required this.onToggleFlash,
    required this.flashMode,
  });

  IconData _getFlashIcon() {
    switch (flashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.always: // FIX: Changed 'FlashMode.on' to 'FlashMode.always'
        return Icons.flash_on;
      case FlashMode.auto:
      default:
        return Icons.flash_auto;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Icon(_getFlashIcon(), size: 32),
              color: Colors.white,
              onPressed: onToggleFlash,
            ),
            ElevatedButton(
              onPressed: onCapture,
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(20),
                backgroundColor: Colors.white,
              ),
              child: const Icon(Icons.camera_alt, color: Colors.black, size: 40),
            ),
            IconButton(
              icon: const Icon(Icons.switch_camera, size: 32),
              color: Colors.white,
              onPressed: onSwitchCamera,
            ),
          ],
        ),
      ),
    );
  }
}