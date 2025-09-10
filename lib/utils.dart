// lib/utils.dart

import 'dart:io';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart'; // Add dependency: permission_handler: ^10.2.0
import 'package:fluttertoast/fluttertoast.dart'; // Add dependency: fluttertoast: ^8.2.2

Future<void> saveToGallery(String path) async {
  // Request permissions if needed
  if (Platform.isAndroid) {
    await [Permission.photos, Permission.storage].request();
  } else if (Platform.isIOS) {
    await Permission.photos.request();
  }

  final result = await ImageGallerySaver.saveFile(path, isReturnPathOfIOS: true);
  if (result['isSuccess'] == true) {
    Fluttertoast.showToast(msg: 'Image saved to gallery!');
  } else {
    Fluttertoast.showToast(msg: 'Failed to save image: ${result['errorMessage']}');
  }
}