/// Timed IT quiz challenge shown when a user hits their rep target.
///
/// Displays a single question with 4 choices and a countdown timer.
/// Returns `true` if the user answered correctly, `false` otherwise.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../Models/workout_quiz.dart';

/// Shows a quiz challenge as a full-screen dialog and returns whether
/// the user passed (`true`) or failed (`false`).
Future<bool> showWorkoutQuizChallenge(
  BuildContext context, {
  required WorkoutQuizQuestion question,
  int timerSeconds = 20,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xDD000000),
    transitionDuration: const Duration(milliseconds: 300),
    transitionBuilder: (ctx, a1, a2, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: a1, curve: Curves.easeOutCubic)),
        child: FadeTransition(opacity: a1, child: child),
      );
    },
    pageBuilder: (ctx, a1, _) => _WorkoutQuizChallengeDialog(
      question: question,
      timerSeconds: timerSeconds,
    ),
  );

  return result ?? false;
}

// ---------------------------------------------------------------------------
// Dialog Widget
// ---------------------------------------------------------------------------

class _WorkoutQuizChallengeDialog extends StatefulWidget {
  final WorkoutQuizQuestion question;
  final int timerSeconds;

  const _WorkoutQuizChallengeDialog({
    required this.question,
    required this.timerSeconds,
  });

  @override
  State<_WorkoutQuizChallengeDialog> createState() =>
      _WorkoutQuizChallengeDialogState();
}

class _WorkoutQuizChallengeDialogState
    extends State<_WorkoutQuizChallengeDialog> {
  late int _remaining;
  Timer? _timer;
  int? _selectedIndex;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _remaining = widget.timerSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _timer?.cancel();
          _handleTimeout();
        }
      });
    });
  }

  void _handleTimeout() {
    if (_selectedIndex != null) return; // already answered
    setState(() {
      _selectedIndex = -1; // mark as timed out
      _isCorrect = false;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop(false);
    });
  }

  void _selectAnswer(int index) {
    if (_selectedIndex != null) return; // already answered
    _timer?.cancel();

    final correct = index == widget.question.correctIndex;
    setState(() {
      _selectedIndex = index;
      _isCorrect = correct;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop(correct);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final timerFraction = _remaining / widget.timerSeconds;
    final timerColor = _remaining <= 5
        ? Colors.redAccent
        : const Color(0xFF00D9FF);

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ---- Header with "QUIZ CHALLENGE" banner --------------------
              const Text(
                '🧠  QUIZ CHALLENGE',
                style: TextStyle(
                  color: Color(0xFF00D9FF),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isCorrect == null
                    ? 'Answer correctly to finish your workout!'
                    : (_isCorrect!
                        ? '✅  Correct! Workout complete!'
                        : '❌  Wrong! Keep exercising!'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _isCorrect == null
                      ? Colors.white70
                      : (_isCorrect! ? Colors.greenAccent : Colors.redAccent),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 20),

              // ---- Countdown Timer Ring -----------------------------------
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: timerFraction,
                        strokeWidth: 6,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(timerColor),
                      ),
                    ),
                    Text(
                      '$_remaining',
                      style: TextStyle(
                        color: timerColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ---- Question Card ------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
                  ),
                ),
                child: Text(
                  widget.question.question,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ---- Answer Options -----------------------------------------
              ...List.generate(widget.question.options.length, (i) {
                final isSelected = _selectedIndex == i;
                final isCorrectOption = i == widget.question.correctIndex;
                final showResult = _selectedIndex != null;

                Color cardColor = const Color(0xFF1A1F3A);
                Color borderColor = Colors.transparent;

                if (showResult) {
                  if (isCorrectOption) {
                    cardColor = Colors.green.withValues(alpha: 0.25);
                    borderColor = Colors.greenAccent;
                  } else if (isSelected && !isCorrectOption) {
                    cardColor = Colors.red.withValues(alpha: 0.25);
                    borderColor = Colors.redAccent;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _selectedIndex == null ? () => _selectAnswer(i) : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor,
                            width: borderColor == Colors.transparent ? 0 : 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Letter badge (A, B, C, D)
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: showResult && isCorrectOption
                                    ? const LinearGradient(
                                        colors: [
                                          Colors.green,
                                          Colors.greenAccent,
                                        ],
                                      )
                                    : (showResult && isSelected && !isCorrectOption
                                        ? const LinearGradient(
                                            colors: [
                                              Colors.red,
                                              Colors.redAccent,
                                            ],
                                          )
                                        : const LinearGradient(
                                            colors: [
                                              Color(0xFF00D9FF),
                                              Color(0xFFFF006E),
                                            ],
                                          )),
                              ),
                              child: Center(
                                child: showResult
                                    ? Icon(
                                        isCorrectOption
                                            ? Icons.check
                                            : (isSelected ? Icons.close : null),
                                        color: Colors.white,
                                        size: 18,
                                      )
                                    : Text(
                                        String.fromCharCode(65 + i),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                widget.question.options[i],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  decoration: TextDecoration.none,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
