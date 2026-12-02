import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  static Future<Uint8List?> takePhoto(BuildContext context) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
  }

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  Future<void> _cameraWork = Future<void>.value();

  int? _cameraIndex;
  bool _active = true;
  bool _loading = true;
  bool _takingPhoto = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateCamera();
  }

  Future<void> _releaseCamera() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  void _updateCamera() {
    _cameraWork = _cameraWork.then((_) async {
      try {
        await _releaseCamera();
        if (!mounted || !_active) return;

        if (_cameras.isEmpty) {
          _cameras = await availableCameras();
        }
        if (!mounted || !_active) return;
        if (_cameras.isEmpty) {
          setState(() {
            _loading = false;
            _error = 'No camera is available on this device.';
          });
          return;
        }

        final backIndex = _cameras.indexWhere(
              (camera) => camera.lensDirection == CameraLensDirection.back,
        );
        final index = _cameraIndex ?? (backIndex < 0 ? 0 : backIndex);
        final controller = CameraController(
          _cameras[index],
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );
        _controller = controller;
        await controller.initialize();

        if (!mounted || !_active) {
          await _releaseCamera();
          return;
        }

        setState(() {
          _cameraIndex = index;
          _loading = false;
          _error = null;
        });
      } on CameraException catch (error) {
        if (!mounted || !_active) return;

        setState(() {
          _loading = false;
          _error = error.code == 'CameraAccessDenied'
              ? 'Allow camera access in Android Settings to take a photo.'
              : 'Could not open the camera (${error.code}).';
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_active == active) return;

    setState(() {
      _active = active;
      _loading = true;
    });
    _updateCamera();
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _takingPhoto) {
      return;
    }

    setState(() => _takingPhoto = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (mounted && _active) Navigator.of(context).pop(bytes);
    } on CameraException catch (error) {
      if (mounted && _active) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not take the photo (${error.code}).')),
        );
      }
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  void _switchCamera() {
    setState(() {
      _cameraIndex = (_cameraIndex! + 1) % _cameras.length;
      _loading = true;
    });
    _updateCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _active = false;
    _cameraWork = _cameraWork.then((_) => _releaseCamera());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = _active &&
        !_loading &&
        _error == null &&
        controller != null &&
        controller.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Take an outfit photo'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ready
                    ? CameraPreview(controller)
                    : _error != null && !_loading
                    ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                )
                    : const CircularProgressIndicator(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: ready && !_takingPhoto ? _capture : null,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Take photo'),
                  ),
                  if (_cameras.length > 1)
                    IconButton(
                      tooltip: 'Switch camera',
                      onPressed: ready && !_takingPhoto ? _switchCamera : null,
                      icon: const Icon(Icons.cameraswitch_outlined),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}