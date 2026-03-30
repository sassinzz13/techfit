/// Pose Comparison Engine – validates exercise form using vector geometry.
///
/// Converts raw MediaPipe/ML Kit landmark coordinates into joint angles and
/// determines rep counts, form quality, and plank alignment.
library;

import 'dart:math' as math;

import '../Models/exercise.dart';
import '../Models/workout_session.dart';

// ---------------------------------------------------------------------------
// Landmark – a single normalised body joint coordinate
// ---------------------------------------------------------------------------

/// Represents a single body landmark with normalised x/y coordinates (0..1)
/// and a detection confidence score.
class Landmark {
  /// Horizontal position normalised to [0.0, 1.0] (left→right).
  final double x;

  /// Vertical position normalised to [0.0, 1.0] (top→bottom).
  final double y;

  /// ML-Kit likelihood / visibility score in [0.0, 1.0].
  final double confidence;

  const Landmark({required this.x, required this.y, this.confidence = 1.0});

  /// Map this normalised landmark to canvas-space (Flame overlay) coordinates.
  Landmark toCanvas(double canvasWidth, double canvasHeight) {
    return Landmark(
      x: x * canvasWidth,
      y: y * canvasHeight,
      confidence: confidence,
    );
  }

  @override
  String toString() =>
      'Landmark(x: ${x.toStringAsFixed(3)}, y: ${y.toStringAsFixed(3)}, '
      'conf: ${confidence.toStringAsFixed(2)})';
}

// ---------------------------------------------------------------------------
// Vector helpers
// ---------------------------------------------------------------------------

/// Compute the angle (in degrees) at vertex **b** formed by vectors ba and bc.
///
/// ```
///   a
///    \  ← angle measured here at b
///     b
///    /
///   c
/// ```
double _angleDeg(Landmark a, Landmark b, Landmark c) {
  final ba = math.Point(a.x - b.x, a.y - b.y);
  final bc = math.Point(c.x - b.x, c.y - b.y);

  final dot = ba.x * bc.x + ba.y * bc.y;
  final magBA = math.sqrt(ba.x * ba.x + ba.y * ba.y);
  final magBC = math.sqrt(bc.x * bc.x + bc.y * bc.y);

  if (magBA == 0 || magBC == 0) return 0;

  final cosAngle = (dot / (magBA * magBC)).clamp(-1.0, 1.0);
  return math.acos(cosAngle) * (180.0 / math.pi);
}

/// Percentage deviation of a line from straight (180°).
/// Used for plank back-alignment.
double _deviationPercent(Landmark shoulder, Landmark hip, Landmark ankle) {
  final angle = _angleDeg(shoulder, hip, ankle);
  // 180° = perfectly straight → 0 % deviation.
  return ((180.0 - angle) / 180.0 * 100.0).abs();
}

// ---------------------------------------------------------------------------
// Pose Comparison Engine
// ---------------------------------------------------------------------------

/// Stateless engine that evaluates a map of [Landmark]s against an
/// [ExerciseDefinition] and produces rep counts / form feedback.
class PoseComparisonEngine {
  const PoseComparisonEngine();

  /// Minimum landmark confidence required to consider the pose reliable.
  static const double _minConfidence = 0.5;

  // ---- Public API ----------------------------------------------------------

  /// Evaluate the current frame's [landmarks] (indexed by MediaPipe landmark
  /// id) and mutate the [session] accordingly (rep count, XP events, etc.).
  ///
  /// Returns `true` if a new rep was counted (or milestone reached) so the
  /// caller can trigger a Flame overlay animation.
  bool evaluate({
    required Map<int, Landmark> landmarks,
    required WorkoutSession session,
  }) {
    final exercise = session.exercise;
    final difficulty = session.difficulty;

    switch (exercise.id) {
      case 'push_ups':
        return _evaluatePushUp(landmarks, session, difficulty);
      case 'jumping_jacks':
        return _evaluateJumpingJack(landmarks, session, difficulty);
      case 'squats':
        return _evaluateSquat(landmarks, session, difficulty);
      case 'plank':
        return _evaluatePlank(landmarks, session);
      default:
        return false;
    }
  }

  /// Map a list of raw ML-Kit `PoseLandmark` objects into the engine's
  /// normalised [Landmark] format.
  ///
  /// [rawLandmarks] is expected to be `List<PoseLandmark>` but typed as
  /// `List<dynamic>` to avoid hard-coupling to the ML-Kit package at compile
  /// time.  Each element must expose `.type.index`, `.x`, `.y`, `.likelihood`.
  ///
  /// [imageWidth] and [imageHeight] are the dimensions of the camera frame so
  /// that coordinates can be normalised to 0..1.
  static Map<int, Landmark> normaliseLandmarks(
    List<dynamic> rawLandmarks,
    int imageWidth,
    int imageHeight,
  ) {
    final map = <int, Landmark>{};
    for (final lm in rawLandmarks) {
      // ignore: avoid_dynamic_calls
      final int index = (lm as dynamic).type.index as int;
      final double x = ((lm as dynamic).x as num).toDouble() / imageWidth;
      final double y = ((lm as dynamic).y as num).toDouble() / imageHeight;
      final double conf = ((lm as dynamic).likelihood as num).toDouble();
      map[index] = Landmark(x: x, y: y, confidence: conf);
    }
    return map;
  }

  // ---- Push-Up Logic -------------------------------------------------------

  bool _evaluatePushUp(
    Map<int, Landmark> lm,
    WorkoutSession session,
    DifficultyLevel diff,
  ) {
    // Use the average of left & right elbow angles.
    final leftAngle = _elbowAngle(lm, side: _Side.left);
    final rightAngle = _elbowAngle(lm, side: _Side.right);
    if (leftAngle == null || rightAngle == null) return false;

    final avgAngle = (leftAngle + rightAngle) / 2;
    session.lastAngleDebug = 'Elbow: ${avgAngle.toStringAsFixed(1)}°';
    final thresholds = session.exercise.thresholds[diff];
    if (thresholds == null) return false;

    return _countAngleRep(avgAngle, session, thresholds);
  }

  double? _elbowAngle(Map<int, Landmark> lm, {required _Side side}) {
    // Left side: Shoulder=11, Elbow=13, Wrist=15
    // Right side: Shoulder=12, Elbow=14, Wrist=16
    final int shoulderIdx = side == _Side.left ? 11 : 12;
    final int elbowIdx = side == _Side.left ? 13 : 14;
    final int wristIdx = side == _Side.left ? 15 : 16;

    final shoulder = lm[shoulderIdx];
    final elbow = lm[elbowIdx];
    final wrist = lm[wristIdx];

    if (shoulder == null || elbow == null || wrist == null) return null;
    if (shoulder.confidence < _minConfidence ||
        elbow.confidence < _minConfidence ||
        wrist.confidence < _minConfidence) {
      return null;
    }

    return _angleDeg(shoulder, elbow, wrist);
  }

  // ---- Jumping Jack Logic ---------------------------------------------------

  bool _evaluateJumpingJack(
    Map<int, Landmark> lm,
    WorkoutSession session,
    DifficultyLevel diff,
  ) {
    final nose = lm[0]; // head reference
    final leftWrist = lm[15];
    final rightWrist = lm[16];
    final leftHip = lm[23];
    final rightHip = lm[24];
    final leftAnkle = lm[27];
    final rightAnkle = lm[28];

    if (nose == null ||
        leftWrist == null ||
        rightWrist == null ||
        leftHip == null ||
        rightHip == null) {
      return false;
    }

    // Wrist above head? (y is top-down, so smaller y = higher).
    final wristsAboveHead = leftWrist.y < nose.y && rightWrist.y < nose.y;
    session.lastAngleDebug = 'Wrists>${wristsAboveHead ? "HEAD" : "low"}';

    // Feet spread? Distance between ankles wider than hips.
    bool feetSpread = false;
    if (leftAnkle != null && rightAnkle != null) {
      final ankleSpread = (leftAnkle.x - rightAnkle.x).abs();
      final hipSpread = (leftHip.x - rightHip.x).abs();
      feetSpread = ankleSpread > hipSpread * 1.4;
    }

    // Wrists below hips = starting position.
    final hipY = (leftHip.y + rightHip.y) / 2;
    final wristsBelowHips = leftWrist.y > hipY && rightWrist.y > hipY;

    // State machine: extended (arms down) → contracted (arms up & feet wide).
    if (session.currentPhase == RepPhase.extended &&
        wristsAboveHead &&
        feetSpread) {
      session.currentPhase = RepPhase.contracted;
    } else if (session.currentPhase == RepPhase.contracted && wristsBelowHips) {
      session.currentPhase = RepPhase.extended;

      final quality = feetSpread ? XpEventQuality.perfect : XpEventQuality.good;
      session.addRep(quality: quality);
      return true;
    }
    return false;
  }

  // ---- Squat Logic ----------------------------------------------------------

  bool _evaluateSquat(
    Map<int, Landmark> lm,
    WorkoutSession session,
    DifficultyLevel diff,
  ) {
    final leftAngle = _kneeAngle(lm, side: _Side.left);
    final rightAngle = _kneeAngle(lm, side: _Side.right);
    if (leftAngle == null || rightAngle == null) return false;

    final avgAngle = (leftAngle + rightAngle) / 2;
    session.lastAngleDebug = 'Knee: ${avgAngle.toStringAsFixed(1)}°';
    final thresholds = session.exercise.thresholds[diff];
    if (thresholds == null) return false;

    return _countAngleRep(avgAngle, session, thresholds);
  }

  double? _kneeAngle(Map<int, Landmark> lm, {required _Side side}) {
    // Left: Hip=23, Knee=25, Ankle=27
    // Right: Hip=24, Knee=26, Ankle=28
    final int hipIdx = side == _Side.left ? 23 : 24;
    final int kneeIdx = side == _Side.left ? 25 : 26;
    final int ankleIdx = side == _Side.left ? 27 : 28;

    final hip = lm[hipIdx];
    final knee = lm[kneeIdx];
    final ankle = lm[ankleIdx];

    if (hip == null || knee == null || ankle == null) return null;
    if (hip.confidence < _minConfidence ||
        knee.confidence < _minConfidence ||
        ankle.confidence < _minConfidence) {
      return null;
    }

    return _angleDeg(hip, knee, ankle);
  }

  // ---- Plank Logic ----------------------------------------------------------

  bool _evaluatePlank(Map<int, Landmark> lm, WorkoutSession session) {
    // Check back alignment: shoulder → hip → ankle should be ~180°.
    final leftDev = _backDeviation(lm, _Side.left);
    final rightDev = _backDeviation(lm, _Side.right);
    if (leftDev == null || rightDev == null) return false;

    final avgDeviation = (leftDev + rightDev) / 2;
    session.lastAngleDebug = 'Deviation: ${avgDeviation.toStringAsFixed(1)}%';
    final maxDev = session.exercise.maxDeviationPercent ?? 15.0;

    if (avgDeviation > maxDev) {
      session.addFormWarning(
        'Fix form! ${avgDeviation.toStringAsFixed(1)}% deviation',
      );
      return true; // true = event emitted (form warning)
    }
    return false;
  }

  double? _backDeviation(Map<int, Landmark> lm, _Side side) {
    final int shoulderIdx = side == _Side.left ? 11 : 12;
    final int hipIdx = side == _Side.left ? 23 : 24;
    final int ankleIdx = side == _Side.left ? 27 : 28;

    final shoulder = lm[shoulderIdx];
    final hip = lm[hipIdx];
    final ankle = lm[ankleIdx];

    if (shoulder == null || hip == null || ankle == null) return null;
    if (shoulder.confidence < _minConfidence ||
        hip.confidence < _minConfidence ||
        ankle.confidence < _minConfidence) {
      return null;
    }

    return _deviationPercent(shoulder, hip, ankle);
  }

  // ---- Shared Rep Counter ---------------------------------------------------

  /// Shared angle-based rep counting state machine:
  ///   extended → contracted → extended = 1 rep.
  bool _countAngleRep(
    double currentAngle,
    WorkoutSession session,
    AngleThresholds thresholds,
  ) {
    if (session.currentPhase == RepPhase.extended &&
        currentAngle < thresholds.contractedAngle) {
      session.currentPhase = RepPhase.contracted;
    } else if (session.currentPhase == RepPhase.contracted &&
        currentAngle > thresholds.extendedAngle) {
      session.currentPhase = RepPhase.extended;

      // Determine quality: was the contracted angle deep enough?
      final diff = thresholds.extendedAngle - currentAngle;
      final quality = diff.abs() <= thresholds.perfectTolerance
          ? XpEventQuality.perfect
          : XpEventQuality.good;

      session.addRep(quality: quality);
      return true;
    }
    return false;
  }
}

// Internal helper enum for left/right side selection.
enum _Side { left, right }
