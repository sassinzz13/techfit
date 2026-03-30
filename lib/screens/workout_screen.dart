/// Workout Screen – the main camera + Flame overlay Stack.
///
/// Layers:
///   1. [CameraPreview]  — live camera feed (background)
///   2. [GameWidget]     — Flame overlay with transparent bg (foreground)
///   3. Flutter HUD      — controls, pause button, exercise info, debug toggle
library;

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';

import '../Models/exercise.dart';
import '../Models/workout_quiz.dart';
import '../Models/workout_session.dart';
import '../game/workout_overlay_game.dart';
import '../screens/workout_quiz_dialog.dart';
import '../state/workout_state.dart';

// ---------------------------------------------------------------------------
// Workout Screen Widget
// ---------------------------------------------------------------------------

class WorkoutScreen extends ConsumerStatefulWidget {
  final ExerciseDefinition exercise;
  final DifficultyLevel difficulty;

  const WorkoutScreen({
    super.key,
    required this.exercise,
    required this.difficulty,
  });

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  late final WorkoutOverlayGame _game;
  StreamSubscription? _xpSub;
  StreamSubscription? _landmarkSub;
  StreamSubscription? _debugSub;
  StreamSubscription? _quizTriggerSub;
  bool _isPaused = false;
  bool _isInitialised = false;
  bool _showDebug = true; // start with debug ON so user can verify detection
  bool _isShowingQuiz = false; // prevent double-showing
  
  // Audio Player for background music
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _game = WorkoutOverlayGame();
    _game.showDebugInfo = _showDebug;
    _initSession();

    // Start background music
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    _audioPlayer.play(AssetSource('images/fitterkarma - Kalapastangan (Lyrics).mp3'));
  }

  Future<void> _initSession() async {
    final notifier = ref.read(workoutProvider.notifier);
    await notifier.startSession(widget.exercise, widget.difficulty);

    // Listen for XP events and forward them to the Flame overlay.
    _xpSub = notifier.xpEventStream.listen((event) {
      _game.pushXpEvent(event);
    });

    // Listen for landmarks to draw skeleton.
    if (notifier.cameraService != null) {
      _landmarkSub =
          notifier.cameraService!.landmarkStream.listen((landmarks) {
        _game.updateLandmarks(landmarks);
      });

      // Listen for debug info (detection status, confidence, etc.)
      _debugSub = notifier.cameraService!.debugStream.listen((info) {
        _game.setDetected(info.isDetected);
      });
    }

    // Listen for quiz trigger when target reps reached.
    _quizTriggerSub = notifier.quizTriggerStream.listen((_) {
      _showQuizChallenge();
    });

    if (mounted) {
      setState(() => _isInitialised = true);
    }
  }

  @override
  void dispose() {
    _xpSub?.cancel();
    _landmarkSub?.cancel();
    _debugSub?.cancel();
    _quizTriggerSub?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    ref.read(workoutProvider.notifier).endSession();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
    if (_isPaused) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.resume();
    }
  }

  void _toggleDebug() {
    setState(() {
      _showDebug = !_showDebug;
      _game.showDebugInfo = _showDebug;
    });
  }

  // ---- Quiz Challenge Flow --------------------------------------------------

  Future<void> _showQuizChallenge() async {
    if (_isShowingQuiz || !mounted) return;
    _isShowingQuiz = true;

    final session = ref.read(workoutProvider);
    if (session == null) return;

    // Pick a random question the user hasn't seen yet.
    final question = WorkoutQuizBank.getRandomQuestion(
      usedIds: session.usedQuestionIds,
    );
    if (question == null) return;
    session.usedQuestionIds.add(question.id);

    // Show the timed quiz dialog.
    final passed = await showWorkoutQuizChallenge(
      context,
      question: question,
      timerSeconds: 20,
    );

    if (!mounted) return;

    // Forward result to the notifier.
    ref.read(workoutProvider.notifier).handleQuizResult(passed);

    _isShowingQuiz = false;

    // If passed, show a completion dialog.
    if (passed) {
      _showWorkoutComplete();
    }
  }

  void _showWorkoutComplete() {
    final session = ref.read(workoutProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Workout Complete! 🎉',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF00D9FF), Color(0xFFFF006E)],
                ),
              ),
              child: const Center(
                child: Icon(Icons.emoji_events, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${session?.totalXp ?? 0} XP earned!',
              style: const TextStyle(
                color: Color(0xFF00D9FF),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${session?.repCount ?? 0} reps completed\n'
              '${session?.quizAttempts ?? 0} quiz retries',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00D9FF),
            ),
            onPressed: () {
              Navigator.pop(ctx);     // close dialog
              Navigator.pop(context); // pop workout screen
            },
            child: const Text('Back to Menu'),
          ),
        ],
      ),
    );
  }

  void _endWorkout() {
    final session = ref.read(workoutProvider);
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F3A),
        title: const Text(
          'End Workout?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          session != null
              ? 'You earned ${session.totalXp} XP with ${session.repCount} reps.'
              : 'Are you sure you want to stop?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continue'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx, true);
              Navigator.pop(context); // pop workout screen
            },
            child: const Text('End'),
          ),
        ],
      ),
    );
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // Watch the workout state so the HUD rebuilds on rep changes.
    final session = ref.watch(workoutProvider);

    // Keep the Flame game in sync.
    _game.updateSession(session);
    if (session != null) {
      _game.setDebugAngleText(session.lastAngleDebug);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ---- LAYER 1: Camera Preview -----------------------------------
            _buildCameraLayer(),

            // ---- LAYER 2: Flame Game Overlay -------------------------------
            Positioned.fill(child: GameWidget(game: _game)),

            // ---- LAYER 3: Flutter HUD Controls -----------------------------
            _buildHudControls(context, session),
          ],
        ),
      ),
    );
  }

  // ---- Layer Builders -------------------------------------------------------

  Widget _buildCameraLayer() {
    final cameraService = ref.read(workoutProvider.notifier).cameraService;

    if (!_isInitialised ||
        cameraService == null ||
        cameraService.cameraController == null ||
        !cameraService.cameraController!.value.isInitialized) {
      // Show a loading state or black background for GPS exercises.
      return Container(
        color: const Color(0xFF0A0E27),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF00D9FF)),
              SizedBox(height: 16),
              Text(
                'Initialising camera…',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: cameraService.cameraController!.value.previewSize!.height,
          height: cameraService.cameraController!.value.previewSize!.width,
          child: CameraPreview(cameraService.cameraController!),
        ),
      ),
    );
  }

  Widget _buildHudControls(BuildContext context, WorkoutSession? session) {
    return Column(
      children: [
        // Top bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Back / End button
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _endWorkout,
              ),
              const Spacer(),
              // Exercise name
              Text(
                widget.exercise.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // Debug toggle
              IconButton(
                icon: Icon(
                  _showDebug ? Icons.bug_report : Icons.bug_report_outlined,
                  color: _showDebug
                      ? const Color(0xFF00FF88)
                      : Colors.white54,
                ),
                onPressed: _toggleDebug,
                tooltip: 'Toggle debug overlay',
              ),
              // Pause button
              IconButton(
                icon: Icon(
                  _isPaused ? Icons.play_arrow : Icons.pause,
                  color: Colors.white,
                ),
                onPressed: _togglePause,
              ),
            ],
          ),
        ),

        const Spacer(),

        // Bottom info bar
        if (session != null)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xCC1A1F3A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoChip(Icons.repeat, '${session.repCount} reps'),
                _buildInfoChip(Icons.star, '${session.totalXp} XP'),
                _buildInfoChip(
                  Icons.flag,
                  '${(session.progress * 100).toStringAsFixed(0)}%',
                ),
                _buildInfoChip(Icons.timer, _formatDuration(session.elapsed)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF00D9FF), size: 20),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
