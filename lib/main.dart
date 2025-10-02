import 'package:flutter/material.dart';

import 'ui/pages/camera_page.dart';

Future<void> main() async {
  runApp(LuminosityDetectionApp());
}

class LuminosityDetectionApp extends StatelessWidget {
  const LuminosityDetectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: CameraPage());
  }
}
