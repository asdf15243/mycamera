// lib/main.dart

import 'package:flutter/material.dart';
import 'camera_page.dart';

void main() {
  // No async or Firebase needed for now
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera App',
      theme: ThemeData.dark(), // Dark theme for camera UI
      home: const CameraPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}