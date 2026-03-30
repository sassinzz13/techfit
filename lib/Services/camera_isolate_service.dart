/// Camera pose detection service.
///
/// Runs Google ML Kit Pose Detection on the main isolate with frame
/// throttling. ML Kit's native layer already processes on background
/// threads, so a separate Dart Isolate is not needed (and would break
/// platform channel communication).
library;

import 'dart:async';
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../engine/pose_comparison_engine.dart';

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

class CameraIsolateService {
  CameraController? _cameraController;
  CameraDescription? _camera;

  /// Stream of normalised landmark maps emitted after every processed frame.
  Stream<Map<int, Landmark>> get landmarkStream => _landmarkController.stream;
  final _landmarkController = StreamController<Map<int, Landmark>>.broadcast();

  /// Stream that emits debug info on every processed frame.
  Stream<PoseDebugInfo> get debugStream => _debugController.stream;
  final _debugController = StreamController<PoseDebugInfo>.broadcast();

  bool _isProcessing = false;
  bool _isInitialised = false;
  int _framesReceived = 0;
  int _framesProcessed = 0;
  int _posesDetected = 0;

  late final PoseDetector _poseDetector;

  /// The active [CameraController] – exposed so the UI can display the preview.
  CameraController? get cameraController => _cameraController;

  /// Whether the service is initialised and ready for detection.
  bool get isInitialised => _isInitialised;

  // ---- Lifecycle -----------------------------------------------------------

  Future<void> initialize() async {
    // 1. Pick the front camera (user-facing for exercises).
    final cameras = await availableCameras();
    _camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    // 2. Create the camera controller.
    _cameraController = CameraController(
      _camera!,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: defaultTargetPlatform == TargetPlatform.android
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await _cameraController!.initialize();

    // 3. Create the pose detector on the main isolate so platform channels work.
    _poseDetector = PoseDetector(
      options: PoseDetectorOptions(
        mode: PoseDetectionMode.stream,
        model: PoseDetectionModel.base,
      ),
    );

    _isInitialised = true;
    debugPrint('[CameraService] ✅ Initialised – camera: ${_camera!.name}, '
        'lens: ${_camera!.lensDirection}');
  }

  /// Begin streaming camera frames for pose detection.
  Future<void> startDetection() async {
    if (!_isInitialised || _cameraController == null) return;

    debugPrint('[CameraService] ▶ Starting image stream…');

    await _cameraController!.startImageStream((CameraImage image) {
      _framesReceived++;
      if (_isProcessing) return; // skip frame – still processing previous one
      _isProcessing = true;
      _processFrame(image);
    });
  }

  /// Process a single camera frame through ML Kit.
  Future<void> _processFrame(CameraImage image) async {
    final stopwatch = Stopwatch()..start();
    try {
      final inputImage = _buildInputImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }

      final poses = await _poseDetector.processImage(inputImage);
      _framesProcessed++;

      if (poses.isNotEmpty) {
        _posesDetected++;
        final pose = poses.first;
        final landmarks = PoseComparisonEngine.normaliseLandmarks(
          pose.landmarks.values.toList(),
          image.width,
          image.height,
        );
        _landmarkController.add(landmarks);

        // Emit debug info.
        _debugController.add(PoseDebugInfo(
          landmarkCount: landmarks.length,
          avgConfidence: _avgConfidence(landmarks),
          processingTimeMs: stopwatch.elapsedMilliseconds,
          framesReceived: _framesReceived,
          framesProcessed: _framesProcessed,
          posesDetected: _posesDetected,
          isDetected: true,
          landmarks: landmarks,
        ));
      } else {
        // No pose found – still emit debug info so the UI shows "not detected".
        _debugController.add(PoseDebugInfo(
          landmarkCount: 0,
          avgConfidence: 0,
          processingTimeMs: stopwatch.elapsedMilliseconds,
          framesReceived: _framesReceived,
          framesProcessed: _framesProcessed,
          posesDetected: _posesDetected,
          isDetected: false,
          landmarks: const {},
        ));
      }
    } catch (e) {
      debugPrint('[CameraService] ❌ Frame error: $e');
      _debugController.add(PoseDebugInfo(
        landmarkCount: 0,
        avgConfidence: 0,
        processingTimeMs: stopwatch.elapsedMilliseconds,
        framesReceived: _framesReceived,
        framesProcessed: _framesProcessed,
        posesDetected: _posesDetected,
        isDetected: false,
        errorMessage: e.toString(),
        landmarks: const {},
      ));
    } finally {
      _isProcessing = false;
    }
  }

  /// Build an [InputImage] from a [CameraImage].
  InputImage? _buildInputImage(CameraImage image) {
    final rotation = _rotationFromSensor(_camera!.sensorOrientation);

    final format = InputImageFormat.values.firstWhere(
      (f) => f.rawValue == image.format.raw,
      orElse: () => InputImageFormat.nv21,
    );

    // For NV21 / BGRA we can pass the bytes directly.
    if (image.planes.isEmpty) return null;

    final bytes = _concatenatePlanes(image);

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  /// Stop the image stream (but keep camera alive for preview).
  Future<void> stopDetection() async {
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
  }

  /// Release all resources.
  Future<void> dispose() async {
    await stopDetection();
    await _poseDetector.close();
    await _cameraController?.dispose();
    await _landmarkController.close();
    await _debugController.close();
    _isInitialised = false;
    debugPrint('[CameraService] 🛑 Disposed – processed $_framesProcessed frames, '
        'detected $_posesDetected poses');
  }

  // ---- Helpers --------------------------------------------------------------

  Uint8List _concatenatePlanes(CameraImage image) {
    final planes = image.planes;
    int totalBytes = 0;
    for (final p in planes) {
      totalBytes += p.bytes.length;
    }
    final result = Uint8List(totalBytes);
    int offset = 0;
    for (final p in planes) {
      result.setRange(offset, offset + p.bytes.length, p.bytes);
      offset += p.bytes.length;
    }
    return result;
  }

  static InputImageRotation _rotationFromSensor(int sensorOrientation) {
    switch (sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  double _avgConfidence(Map<int, Landmark> landmarks) {
    if (landmarks.isEmpty) return 0;
    double sum = 0;
    for (final lm in landmarks.values) {
      sum += lm.confidence;
    }
    return sum / landmarks.length;
  }
}

// ---------------------------------------------------------------------------
// Debug Info DTO
// ---------------------------------------------------------------------------

/// Debug snapshot emitted from the camera service on each processed frame.
class PoseDebugInfo {
  final int landmarkCount;
  final double avgConfidence;
  final int processingTimeMs;
  final int framesReceived;
  final int framesProcessed;
  final int posesDetected;
  final bool isDetected;
  final String? errorMessage;
  final Map<int, Landmark> landmarks;

  const PoseDebugInfo({
    required this.landmarkCount,
    required this.avgConfidence,
    required this.processingTimeMs,
    required this.framesReceived,
    required this.framesProcessed,
    required this.posesDetected,
    required this.isDetected,
    this.errorMessage,
    required this.landmarks,
  });
}
