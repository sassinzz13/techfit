import 'dart:async';
import 'package:flutter/material.dart';
import 'quiz_screen.dart';
import '../Models/user.dart';

class GameScreen extends StatefulWidget {
  final String level;
  final int stage;
  final List<Map<String, dynamic>> exercises;
  final int duration;
  final List<Map<String, dynamic>> questions;

  const GameScreen({
    super.key,
    required this.level,
    required this.stage,
    this.exercises = const [],
    this.duration = 120,
    this.questions = const [],
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _remainingSeconds = 120;
  Timer? _timer;
  bool _isPaused = false;
  int _currentExerciseIndex = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.duration;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            timer.cancel();
            _navigateToQuiz();
          }
        });
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _resetTimer() {
    setState(() {
      _remainingSeconds = widget.duration;
      _isPaused = false;
    });
  }

  void _navigateToQuiz() {
    int scoreEarned = 10;
    User.instance.completeStage(widget.level, widget.stage, scoreEarned);
    User.instance.save(); // persist to SharedPreferences

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuizScreen(level: widget.level, questions: widget.questions),
      ),
    );
  }

  void _nextExercise() {
    if (_currentExerciseIndex < widget.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
      });
    }
  }

  void _previousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
      });
    }
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  IconData _getExerciseIcon(String name) {
    final nameLower = name.toLowerCase();
    if (nameLower.contains('jumping') || nameLower.contains('jack')) {
      return Icons.directions_run;
    } else if (nameLower.contains('push')) {
      return Icons.fitness_center;
    } else if (nameLower.contains('squat') || nameLower.contains('lunge')) {
      return Icons.accessibility_new;
    } else if (nameLower.contains('plank') || nameLower.contains('burpee')) {
      return Icons.timer;
    } else if (nameLower.contains('jog') || nameLower.contains('run')) {
      return Icons.directions_walk;
    } else if (nameLower.contains('mountain')) {
      return Icons.landscape;
    } else if (nameLower.contains('stretch') || nameLower.contains('arm')) {
      return Icons.self_improvement;
    } else if (nameLower.contains('knee')) {
      return Icons.sports_handball;
    } else {
      return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    double progress = _remainingSeconds / widget.duration;
    final hasExercises = widget.exercises.isNotEmpty;
    final currentExercise = hasExercises
        ? widget.exercises[_currentExerciseIndex]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level} - Stage ${widget.stage}'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
            tooltip: _isPaused ? 'Resume' : 'Pause',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetTimer,
            tooltip: 'Reset Timer',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${widget.level} - Stage ${widget.stage}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 32),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _remainingSeconds <= 30
                            ? Colors.red
                            : const Color(0xFF00D9FF),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(_remainingSeconds),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: Colors.white,
                              fontSize: 60,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (_isPaused)
                        Text(
                          'PAUSED',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTimeButton('-30s', () {
                    setState(() {
                      _remainingSeconds = (_remainingSeconds - 30).clamp(
                        0,
                        widget.duration,
                      );
                    });
                  }),
                  const SizedBox(width: 16),
                  _buildTimeButton('+30s', () {
                    setState(() {
                      _remainingSeconds = (_remainingSeconds + 30).clamp(
                        0,
                        widget.duration,
                      );
                    });
                  }),
                ],
              ),
              const SizedBox(height: 32),
              if (hasExercises && currentExercise != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _currentExerciseIndex > 0
                          ? _previousExercise
                          : null,
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: _currentExerciseIndex > 0
                            ? const Color(0xFF00D9FF)
                            : Colors.grey,
                      ),
                    ),
                    Text(
                      'Exercise ${_currentExerciseIndex + 1} of ${widget.exercises.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    IconButton(
                      onPressed:
                          _currentExerciseIndex < widget.exercises.length - 1
                          ? _nextExercise
                          : null,
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color:
                            _currentExerciseIndex < widget.exercises.length - 1
                            ? const Color(0xFF00D9FF)
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          _getExerciseIcon(currentExercise['name']),
                          color: const Color(0xFF00D9FF),
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentExercise['name'],
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildExerciseInfo(
                              Icons.timer,
                              '${currentExercise['duration']}s',
                            ),
                            const SizedBox(width: 24),
                            _buildExerciseInfo(
                              Icons.repeat,
                              '${currentExercise['reps']} reps',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.fitness_center,
                          color: Color(0xFF00D9FF),
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Perform the physical exercise',
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _remainingSeconds > 0
                              ? 'Complete the workout before time runs out!'
                              : "Time's up! Let's check your knowledge.",
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _navigateToQuiz,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Done - Go to Quiz'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2A2F4A),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: Text(label),
    );
  }

  Widget _buildExerciseInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00D9FF), size: 20),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF00D9FF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
