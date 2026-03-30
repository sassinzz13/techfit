/// Defines all exercise types and their configuration for the TechFit workout module.
library;

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

/// The input modality used to track and validate the exercise.
enum ExerciseInputType {
  /// Real-time camera pose detection (MediaPipe / ML Kit).
  camera,

  /// GPS location stream (running, walking).
  gps,

  /// Timer with optional camera-based form check (plank).
  timerWithFormCheck,
}

/// Difficulty tiers that scale range-of-motion thresholds and XP rewards.
enum DifficultyLevel { beginner, intermediate, advanced }

// ---------------------------------------------------------------------------
// Angle Thresholds
// ---------------------------------------------------------------------------

/// Holds the joint-angle thresholds required for counting a valid rep.
///
/// [extendedAngle] is the "open / straight" position (e.g. arms fully extended).
/// [contractedAngle] is the "closed / bent" position (e.g. arms at 90°).
/// A rep is counted when the angle transitions:
///   extended → contracted → extended.
class AngleThresholds {
  /// Angle (in degrees) at which the limb is considered fully extended.
  final double extendedAngle;

  /// Angle (in degrees) at which the limb is considered fully contracted.
  final double contractedAngle;

  /// Tolerance band applied to the "Perfect" zone (±degrees).
  final double perfectTolerance;

  const AngleThresholds({
    required this.extendedAngle,
    required this.contractedAngle,
    this.perfectTolerance = 5.0,
  });
}

// ---------------------------------------------------------------------------
// Exercise Definition
// ---------------------------------------------------------------------------

/// Immutable definition of a single exercise.
class ExerciseDefinition {
  final String id;
  final String name;
  final String description;
  final ExerciseInputType inputType;

  /// MediaPipe landmark indices used for detection (camera exercises only).
  final List<int> landmarkIndices;

  /// Per-difficulty angle thresholds (camera exercises only).
  final Map<DifficultyLevel, AngleThresholds> thresholds;

  /// Target rep count (camera exercises) or distance in meters (GPS) or
  /// hold duration in seconds (timer).
  final Map<DifficultyLevel, int> targets;

  /// XP awarded per validated rep or distance milestone.
  final int xpPerUnit;

  /// Duration in seconds for timed exercises (plank).
  final int? holdDurationSeconds;

  /// Maximum back-alignment deviation (degrees) before a form warning (plank).
  final double? maxDeviationPercent;

  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.inputType,
    this.landmarkIndices = const [],
    this.thresholds = const {},
    this.targets = const {},
    this.xpPerUnit = 10,
    this.holdDurationSeconds,
    this.maxDeviationPercent,
  });
}

// ---------------------------------------------------------------------------
// Exercise Catalogue
// ---------------------------------------------------------------------------

/// Central catalogue of all supported exercises.
class ExerciseCatalogue {
  ExerciseCatalogue._();

  // -- Push-Ups --------------------------------------------------------------
  static const pushUps = ExerciseDefinition(
    id: 'push_ups',
    name: 'Push-Ups',
    description: 'Camera-tracked push-ups using elbow angle detection.',
    inputType: ExerciseInputType.camera,
    // Shoulders(11,12), Elbows(13,14), Wrists(15,16)
    landmarkIndices: [11, 12, 13, 14, 15, 16],
    thresholds: {
      DifficultyLevel.beginner: AngleThresholds(
        extendedAngle: 150,
        contractedAngle: 100,
        perfectTolerance: 10,
      ),
      DifficultyLevel.intermediate: AngleThresholds(
        extendedAngle: 160,
        contractedAngle: 90,
        perfectTolerance: 7,
      ),
      DifficultyLevel.advanced: AngleThresholds(
        extendedAngle: 170,
        contractedAngle: 80,
        perfectTolerance: 5,
      ),
    },
    targets: {
      DifficultyLevel.beginner: 10,
      DifficultyLevel.intermediate: 20,
      DifficultyLevel.advanced: 35,
    },
    xpPerUnit: 15,
  );

  // -- Jumping Jacks ----------------------------------------------------------
  static const jumpingJacks = ExerciseDefinition(
    id: 'jumping_jacks',
    name: 'Jumping Jacks',
    description:
        'Camera-tracked jumping jacks using wrist-above-head detection.',
    inputType: ExerciseInputType.camera,
    // Wrists(15,16), Nose/Head(0), Hips(23,24), Ankles(27,28)
    landmarkIndices: [0, 15, 16, 23, 24, 27, 28],
    thresholds: {
      DifficultyLevel.beginner: AngleThresholds(
        extendedAngle: 160,
        contractedAngle: 90,
        perfectTolerance: 12,
      ),
      DifficultyLevel.intermediate: AngleThresholds(
        extendedAngle: 170,
        contractedAngle: 80,
        perfectTolerance: 8,
      ),
      DifficultyLevel.advanced: AngleThresholds(
        extendedAngle: 175,
        contractedAngle: 70,
        perfectTolerance: 5,
      ),
    },
    targets: {
      DifficultyLevel.beginner: 15,
      DifficultyLevel.intermediate: 30,
      DifficultyLevel.advanced: 50,
    },
    xpPerUnit: 10,
  );

  // -- Squats -----------------------------------------------------------------
  static const squats = ExerciseDefinition(
    id: 'squats',
    name: 'Squats',
    description: 'Camera-tracked squats using knee angle detection.',
    inputType: ExerciseInputType.camera,
    // Hips(23,24), Knees(25,26), Ankles(27,28)
    landmarkIndices: [23, 24, 25, 26, 27, 28],
    thresholds: {
      DifficultyLevel.beginner: AngleThresholds(
        extendedAngle: 160,
        contractedAngle: 110,
        perfectTolerance: 10,
      ),
      DifficultyLevel.intermediate: AngleThresholds(
        extendedAngle: 170,
        contractedAngle: 100,
        perfectTolerance: 7,
      ),
      DifficultyLevel.advanced: AngleThresholds(
        extendedAngle: 175,
        contractedAngle: 90,
        perfectTolerance: 5,
      ),
    },
    targets: {
      DifficultyLevel.beginner: 12,
      DifficultyLevel.intermediate: 25,
      DifficultyLevel.advanced: 40,
    },
    xpPerUnit: 12,
  );

  // -- Running / Walking (GPS) ------------------------------------------------
  static const running = ExerciseDefinition(
    id: 'running',
    name: 'Running / Walking',
    description: 'GPS-tracked distance exercise. Every 100 m earns points.',
    inputType: ExerciseInputType.gps,
    targets: {
      DifficultyLevel.beginner: 500, // meters
      DifficultyLevel.intermediate: 1000,
      DifficultyLevel.advanced: 2000,
    },
    xpPerUnit: 20, // per 100 m
  );

  // -- Plank (Timer + Form Check) ---------------------------------------------
  static const plank = ExerciseDefinition(
    id: 'plank',
    name: 'Plank',
    description: 'Timer-based plank with camera form-check overlay.',
    inputType: ExerciseInputType.timerWithFormCheck,
    // Shoulders(11,12), Hips(23,24), Ankles(27,28) for back alignment
    landmarkIndices: [11, 12, 23, 24, 27, 28],
    holdDurationSeconds: 30,
    maxDeviationPercent: 15.0,
    targets: {
      DifficultyLevel.beginner: 30, // seconds
      DifficultyLevel.intermediate: 60,
      DifficultyLevel.advanced: 90,
    },
    xpPerUnit: 25, // per completed hold
  );

  /// All exercises in a convenient list.
  static const List<ExerciseDefinition> all = [
    pushUps,
    jumpingJacks,
    squats,
    running,
    plank,
  ];

  /// Lookup by [id].
  static ExerciseDefinition? byId(String id) {
    try {
      return all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
