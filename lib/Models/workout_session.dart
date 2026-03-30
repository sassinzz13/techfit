/// Data model for a single workout session and its real-time events.
library;

import 'exercise.dart';

// ---------------------------------------------------------------------------
// XP Event – emitted to the Flame overlay on every validated action
// ---------------------------------------------------------------------------

enum XpEventQuality {
  /// Angle/form within the "perfect tolerance" band.
  perfect,

  /// Valid rep but outside perfect range.
  good,

  /// Form warning (plank deviation, partial range of motion).
  warning,
}

/// A single XP event pushed to the Flame game overlay.
class XpEvent {
  final XpEventQuality quality;
  final int xpAwarded;
  final String label; // e.g. "Perfect!", "+20 XP"
  final DateTime timestamp;

  XpEvent({
    required this.quality,
    required this.xpAwarded,
    required this.label,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

// ---------------------------------------------------------------------------
// Rep State – tracks the phase of a single repetition
// ---------------------------------------------------------------------------

enum RepPhase {
  /// Limbs are in the extended / starting position.
  extended,

  /// Limbs have reached the contracted position.
  contracted,
}

// ---------------------------------------------------------------------------
// Workout Session – aggregate state for one exercise bout
// ---------------------------------------------------------------------------

class WorkoutSession {
  final ExerciseDefinition exercise;
  final DifficultyLevel difficulty;

  /// Number of validated reps so far.
  int repCount = 0;

  /// Current rep-detection phase (camera exercises).
  RepPhase currentPhase = RepPhase.extended;

  /// Accumulated XP earned during this session.
  int totalXp = 0;

  /// Distance covered in meters (GPS exercises).
  double distanceCovered = 0.0;

  /// Time held in seconds (plank / timer exercises).
  int holdTimeSeconds = 0;

  /// Debug string showing the last computed angle (e.g. "Knee: 134.2°").
  String lastAngleDebug = '';

  // ---- Quiz Challenge State ------------------------------------------------

  /// Whether the user has hit the target and is waiting for a quiz.
  bool isAwaitingQuiz = false;

  /// Whether the user passed the quiz and the workout is truly complete.
  bool quizPassed = false;

  /// How many quiz attempts the user has had this session.
  int quizAttempts = 0;

  /// Extra penalty reps added after each failed quiz.
  static const int penaltyReps = 5;

  /// Track used question IDs so the same question isn't repeated.
  final Set<int> usedQuestionIds = {};

  /// Running list of XP events for the Flame overlay to consume.
  final List<XpEvent> xpEvents = [];

  /// Whether the session is currently active.
  bool isActive = false;

  /// Session start time.
  DateTime? startedAt;

  /// Session end time.
  DateTime? endedAt;

  WorkoutSession({required this.exercise, required this.difficulty});

  // ---- Convenience Accessors -----------------------------------------------

  /// The base target value (from exercise catalogue).
  int get baseTarget =>
      exercise.targets[difficulty] ?? exercise.targets.values.first;

  /// The effective target including penalty reps from failed quizzes.
  int get target => baseTarget + (quizAttempts * penaltyReps);

  /// Progress fraction 0.0 → 1.0.
  double get progress {
    if (target == 0) return 0;
    switch (exercise.inputType) {
      case ExerciseInputType.camera:
        return (repCount / target).clamp(0.0, 1.0);
      case ExerciseInputType.gps:
        return (distanceCovered / target).clamp(0.0, 1.0);
      case ExerciseInputType.timerWithFormCheck:
        return (holdTimeSeconds / target).clamp(0.0, 1.0);
    }
  }

  /// Whether the user has reached the current target (triggers a quiz).
  bool get isComplete => progress >= 1.0;

  /// Whether the entire workout is truly done (quiz passed after target).
  bool get isWorkoutFinished => quizPassed;

  /// Duration of the session so far.
  Duration get elapsed {
    if (startedAt == null) return Duration.zero;
    return (endedAt ?? DateTime.now()).difference(startedAt!);
  }

  // ---- Mutators ------------------------------------------------------------

  void start() {
    isActive = true;
    startedAt = DateTime.now();
  }

  void stop() {
    isActive = false;
    endedAt = DateTime.now();
  }

  /// Register a new rep and emit an XP event.
  XpEvent addRep({required XpEventQuality quality}) {
    repCount++;
    final xp = quality == XpEventQuality.perfect
        ? exercise.xpPerUnit
        : (exercise.xpPerUnit * 0.6).round();
    totalXp += xp;

    final label = quality == XpEventQuality.perfect
        ? 'Perfect! +$xp XP'
        : 'Good! +$xp XP';
    final event = XpEvent(quality: quality, xpAwarded: xp, label: label);
    xpEvents.add(event);
    return event;
  }

  /// Register distance milestone (GPS).
  XpEvent addDistanceMilestone(double meters) {
    distanceCovered = meters;
    final milestones = (meters / 100).floor();
    final xp = exercise.xpPerUnit;
    totalXp = milestones * xp;

    final event = XpEvent(
      quality: XpEventQuality.good,
      xpAwarded: xp,
      label: '${meters.toStringAsFixed(0)} m – +$xp XP',
    );
    xpEvents.add(event);
    return event;
  }

  /// Register a form warning (plank deviation).
  XpEvent addFormWarning(String message) {
    final event = XpEvent(
      quality: XpEventQuality.warning,
      xpAwarded: 0,
      label: message,
    );
    xpEvents.add(event);
    return event;
  }
}
