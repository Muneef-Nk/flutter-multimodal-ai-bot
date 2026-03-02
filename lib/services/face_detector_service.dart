import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectorService {
  late FaceDetector _faceDetector;

  FaceDetectorService() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast, enableTracking: true),
    );
  }

  Future<List<Face>> detectFaces(CameraImage image, CameraController controller) async {
    final inputImage = _inputImageFromCameraImage(image, controller);
    if (inputImage == null) return [];
    return await _faceDetector.processImage(inputImage);
  }

  InputImage? _inputImageFromCameraImage(CameraImage image, CameraController controller) {
    final sensorOrientation = controller.description.sensorOrientation;
    final inputImageFormat = InputImageFormatValue.fromRawValue(image.format.raw);
    if (inputImageFormat == null) return null;

    final plane = image.planes.first;

    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation:
            InputImageRotationValue.fromRawValue(sensorOrientation) ??
            InputImageRotation.rotation0deg,
        format: inputImageFormat,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  void dispose() {
    _faceDetector.close();
  }
}
