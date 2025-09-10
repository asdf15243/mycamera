// lib/image_review_overlay.dart

import 'dart:io';
import 'package:flutter/material.dart';

class ImageReviewOverlay extends StatefulWidget {
  final String imagePath;
  final VoidCallback onSelect;
  final VoidCallback onReject;

  const ImageReviewOverlay({
    super.key,
    required this.imagePath,
    required this.onSelect,
    required this.onReject,
  });

  @override
  State<ImageReviewOverlay> createState() => _ImageReviewOverlayState();
}

class _ImageReviewOverlayState extends State<ImageReviewOverlay> {
  bool _isImageLoaded = false;

  @override
  void initState() {
    super.initState();
    // Preload the image
    _preloadImage();
  }

  Future<void> _preloadImage() async {
    final image = FileImage(File(widget.imagePath));
    final stream = image.resolve(const ImageConfiguration());

    stream.addListener(ImageStreamListener(
          (info, _) {
        if (mounted) {
          setState(() {
            _isImageLoaded = true;
          });
        }
      },
      onError: (_, __) {
        if (mounted) {
          setState(() {
            _isImageLoaded = true;
          });
        }
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Expanded container for the image (same as original)
          Expanded(
            child: _isImageLoaded
                ? Image.file(
              File(widget.imagePath),
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            )
                : Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ),

          // Buttons container (same as original)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: widget.onReject,
                  icon: const Icon(Icons.close),
                  label: const Text('Retake'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: widget.onSelect,
                  icon: const Icon(Icons.check),
                  label: const Text('Save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}