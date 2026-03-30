/// Riverpod-based state management for the workout module.
///
/// Provides reactive state for workout sessions, XP tracking, and dashboard
/// synchronisation so all UI layers (Flutter widgets + Flame overlay) stay in
/// sync.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Models/exercise.dart';
import '../Models/workout_session.dart';
import '../Models/user.dart';
import '../engine/pose_comparison_engine.dart';
import '../Services/camera_isolate_service.dart';
import '../Services/gps_workout_service.dart';

// ---------------------------------------------------------------------------
// Workout Notifier – central workout state machine
// ---------------------------------------------------------------------------

/// The main state holder for an active workout.
///
/// Manages the [WorkoutSession], wires up the appropriate tracking service
/// (camera / GPS), processes incoming data through the [PoseComparisonEngine],
/// and emits XP events for the Flame overlay.
class WorkoutNotifier extends StateNotifier<WorkoutSession?> {
  WorkoutNotifier() : super(null);

  final PoseComparisonEngine _engine = const PoseComparisonEngine();
  CameraIsolateService? _cameraService;
  GpsWorkoutService? _gpsService;
  StreamSubscription? _landmarkSub;
  StreamSubscription? _distanceSub;
  StreamSubscription? _milestoneSub;
  Timer? _plankTimer;

  /// Stream of [XpEvent]s for the Flame overlay to react to.
  Stream<XpEvent> get xpEventStream => _xpEventController.stream;
  final _xpEventController = StreamController<XpEvent>.broadcast();

  /// Fired when the user hits their rep target and needs to answer a quiz.
  Stream<void> get quizTriggerStream => _quizTriggerController.stream;
  final _quizTriggerController = StreamController<void>.broadcast();

  /// The active camera service (so the workout screen can display the preview).
  CameraIsolateService? get cameraService => _cameraService;

  // ---- Session Lifecycle ----------------------------------------------------

  /// Start a new workout session for the given exercise and difficulty.
  Future<void> startSession(
    ExerciseDefinition exercise,
    DifficultyLevel difficulty,
  ) async {
    // Clean up any prior session.
    await endSession();

    final session = WorkoutSession(exercise: exercise, difficulty: difficulty);
    session.start();
    state = session;

    switch (exercise.inputType) {
      case ExerciseInputType.camera:
      case ExerciseInputType.timerWithFormCheck:
        await _startCameraSession(session);
      case ExerciseInputType.gps:
        await _startGpsSession(session);
    }
  }

  /// End the current session, sync results to the [User] singleton, and
  /// release resources.
  Future<void> endSession() async {
    final session = state;
    session?.stop();

    // Persist all stats to User model.
    if (session != null && session.isActive == false && session.startedAt != null) {
      final user = User.instance;

      // Accumulate totals.
      user.totalXp += session.totalXp;
      user.totalScore += session.totalXp;
      user.totalReps += session.repCount;
      user.exercisesCompleted++;
      user.totalWorkoutSeconds += session.elapsed.inSeconds;

      // Quiz stats.
      if (session.quizPassed) {
        user.workoutQuizzesPassed++;
      }
      user.workoutQuizzesFailed += session.quizAttempts; // each failed attempt

      // Record in workout history.
      user.workoutHistory.add(WorkoutHistoryEntry(
        exerciseName: session.exercise.name,
        difficulty: session.difficulty.name,
        reps: session.repCount,
        xpEarned: session.totalXp,
        durationSeconds: session.elapsed.inSeconds,
        quizAttempts: session.quizAttempts,
        quizPassed: session.quizPassed,
        completedAt: DateTime.now(),
      ));

      // Persist to SharedPreferences.
      await user.save();
    }

    await _landmarkSub?.cancel();
    await _distanceSub?.cancel();
    await _milestoneSub?.cancel();
    _plankTimer?.cancel();

    await _cameraService?.dispose();
    await _gpsService?.dispose();

    _cameraService = null;
    _gpsService = null;
    _landmarkSub = null;
    _distanceSub = null;
    _milestoneSub = null;
    _plankTimer = null;

    state = null;
  }

  // ---- Camera Exercises -----------------------------------------------------

  Future<void> _startCameraSession(WorkoutSession session) async {
    _cameraService = CameraIsolateService();
    await _cameraService!.initialize();
    await _cameraService!.startDetection();

    _landmarkSub = _cameraService!.landmarkStream.listen((landmarks) {
      // Don't process frames while awaiting quiz or already finished.
      if (session.isAwaitingQuiz || session.quizPassed) return;

      final eventFired = _engine.evaluate(
        landmarks: landmarks,
        session: session,
      );

      if (eventFired && session.xpEvents.isNotEmpty) {
        _xpEventController.add(session.xpEvents.last);
      }

      // Check if the user just reached the target → trigger quiz.
      if (session.isComplete && !session.isAwaitingQuiz && !session.quizPassed) {
        session.isAwaitingQuiz = true;
        _quizTriggerController.add(null);
      }

      // Force a state update so consumers rebuild.
      state = session;
    });

    // Plank hold timer.
    if (session.exercise.inputType == ExerciseInputType.timerWithFormCheck) {
      _plankTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        session.holdTimeSeconds++;
        state = session;
      });
    }
  }

  // ---- GPS Exercises --------------------------------------------------------

  Future<void> _startGpsSession(WorkoutSession session) async {
    _gpsService = GpsWorkoutService();
    final ok = await _gpsService!.start();
    if (!ok) return;

    _distanceSub = _gpsService!.distanceStream.listen((meters) {
      _gpsService!.syncToSession(session);
      state = session;
    });

    _milestoneSub = _gpsService!.milestoneStream.listen((meters) {
      if (session.xpEvents.isNotEmpty) {
        _xpEventController.add(session.xpEvents.last);
      }
    });
  }

  @override
  void dispose() {
    endSession();
    _xpEventController.close();
    _quizTriggerController.close();
    super.dispose();
  }

  // ---- Quiz Result Handling -------------------------------------------------

  /// Call after the quiz dialog returns. [passed] = user answered correctly.
  void handleQuizResult(bool passed) {
    final session = state;
    if (session == null) return;

    session.isAwaitingQuiz = false;

    if (passed) {
      // Quiz passed → workout complete!
      session.quizPassed = true;

      // Bonus XP for passing the quiz.
      final bonusXp = 50 + (session.quizAttempts * 10); // more bonus if it took retries
      session.totalXp += bonusXp;
      final event = XpEvent(
        quality: XpEventQuality.perfect,
        xpAwarded: bonusXp,
        label: 'Quiz Passed! +$bonusXp XP 🎉',
      );
      session.xpEvents.add(event);
      _xpEventController.add(event);
    } else {
      // Quiz failed → add penalty reps and continue.
      session.quizAttempts++;
      final event = XpEvent(
        quality: XpEventQuality.warning,
        xpAwarded: 0,
        label: 'Wrong! +${WorkoutSession.penaltyReps} more reps!',
      );
      session.xpEvents.add(event);
      _xpEventController.add(event);
    }

    state = session;
  }
}

// ---------------------------------------------------------------------------
// Riverpod Providers
// ---------------------------------------------------------------------------

/// Main workout state provider.
final workoutProvider = StateNotifierProvider<WorkoutNotifier, WorkoutSession?>(
  (ref) {
    return WorkoutNotifier();
  },
);

/// Convenience provider for the XP event stream.
final xpEventStreamProvider = StreamProvider<XpEvent>((ref) {
  return ref.watch(workoutProvider.notifier).xpEventStream;
});
