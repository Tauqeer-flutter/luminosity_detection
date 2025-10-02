import 'dart:async';
import 'dart:developer';

import 'package:ambient_light/ambient_light.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:image/image.dart';
import 'package:luminosity_detection/utils/camera_utils.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  bool _busy = false;
  double _brightness = 0.0;
  double _lightSensorBrightness = 0.0;
  final AmbientLight _ambientLight = AmbientLight(frontCamera: false);
  StreamSubscription<double>? _streamSubscription;

  @override
  void initState() {
    init();
    super.initState();
  }

  Future<void> init() async {
    _streamSubscription = _ambientLight.ambientLightStream.listen((event) {
      if (mounted) {
        setState(() {
          _lightSensorBrightness = event;
        });
      }
    });
    final cameras = await availableCameras();
    final backCameras = cameras.where(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );
    if (backCameras.isEmpty) {
      log('NO cameras found!');
      return;
    }
    _controller = CameraController(backCameras.first, ResolutionPreset.max);
    await _controller!.initialize();
    await _controller!.startImageStream(_onImageStream);
    setState(() {});
  }

  Future<void> _onImageStream(CameraImage cameraImage) async {
    if (_busy) {
      log('SKIPPED');
      return;
    }
    _busy = true;
    final Image image = cameraImage.convertYUV420ToImage();
    var pixels = image.data!.buffer.asUint8List();
    double colorSum = 0;
    for (int i = 0; i < pixels.length; i++) {
      int pixel = pixels[i];

      // Correct RGB extraction (depends on your pixel format)
      // For ARGB format:
      int r = (pixel >> 16) & 0xFF;
      int g = (pixel >> 8) & 0xFF;
      int b = pixel & 0xFF;

      // Use perceptually-weighted luminosity formula
      double luminosity = (0.299 * r) + (0.587 * g) + (0.114 * b);
      colorSum += luminosity;
    }

    final brightness = (colorSum / pixels.length).round();
    log('BRIGHTNESS: $brightness');
    if (brightness != _brightness) {
      _brightness = brightness.toDouble();
      setState(() {});
    }
    _busy = false;
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    _controller?.stopImageStream();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: _buildCamera()));
  }

  Widget _buildCamera() {
    if (_controller == null) {
      return const CircularProgressIndicator();
    }
    return SafeArea(
      child: Stack(
        children: [
          Center(child: CameraPreview(_controller!)),
          Positioned(
            top: 10,
            left: 10,
            child: Column(
              children: [
                Text(
                  'Brightness: $_brightness',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Light Sensor: $_lightSensorBrightness',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
