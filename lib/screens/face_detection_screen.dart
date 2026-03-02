import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../services/face_detector_service.dart';

class FaceDetectionScreen extends StatefulWidget {
  const FaceDetectionScreen({super.key});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  CameraController? _cameraController;
  final FaceDetectorService _detectorService = FaceDetectorService();

  bool _isBusy = false;
  List<Face> _faces = [];
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front);

    _cameraController = CameraController(frontCamera, ResolutionPreset.high, enableAudio: false);
    await _cameraController!.initialize();

    _cameraController!.startImageStream((image) async {
      if (_isBusy) return;
      _isBusy = true;

      final faces = await _detectorService.detectFaces(image, _cameraController!);

      if (mounted) {
        setState(() {
          _faces = faces;
          _imageSize = Size(image.width.toDouble(), image.height.toDouble());
        });
      }
      _isBusy = false;
    });
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _detectorService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Face Detection", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          if (_imageSize != null)
            CustomPaint(
              painter: FacePainter(
                _faces,
                _imageSize!,
                _cameraController!.description.lensDirection,
              ),
            ),
          _buildStatusOverlay(),
        ],
      ),
    );
  }

  Widget _buildStatusOverlay() {
    return Positioned(
      bottom: 40,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Icon(Icons.face, color: _faces.isNotEmpty ? Colors.cyan : Colors.white24, size: 32),
            const SizedBox(width: 16),
            Text(
              _faces.isEmpty ? "Scanning..." : "${_faces.length} Face(s) Detected",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FacePainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final CameraLensDirection lensDirection;

  FacePainter(this.faces, this.imageSize, this.lensDirection);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.cyanAccent;

    for (final face in faces) {
      final double scaleX = size.width / imageSize.height;
      final double scaleY = size.height / imageSize.width;

      final rect = lensDirection == CameraLensDirection.front
          ? Rect.fromLTRB(
              size.width - (face.boundingBox.right * scaleX),
              face.boundingBox.top * scaleY,
              size.width - (face.boundingBox.left * scaleX),
              face.boundingBox.bottom * scaleY,
            )
          : Rect.fromLTRB(
              face.boundingBox.left * scaleX,
              face.boundingBox.top * scaleY,
              face.boundingBox.right * scaleX,
              face.boundingBox.bottom * scaleY,
            );

      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), paint);
    }
  }

  @override
  bool shouldRepaint(FacePainter oldDelegate) => true;
}
