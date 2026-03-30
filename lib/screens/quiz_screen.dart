import 'dart:async';
import 'package:flutter/material.dart';
import '../Models/user.dart';
import 'dashboard_screen.dart';

class QuizScreen extends StatefulWidget {
  final String level;
  final List<Map<String, dynamic>> questions;

  const QuizScreen({super.key, required this.level, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  static const int _questionTimer = 30;
  int _remainingSeconds = _questionTimer;
  Timer? _timer;
  bool _isPaused = false;
  int? _selectedAnswer;

  List<Map<String, dynamic>> get questions => widget.questions.isNotEmpty
      ? widget.questions
      : [
          {
            'question': 'What does HTTP stand for?',
            'options': [
              'HyperText Transfer Protocol',
              'High Tech Transfer Program',
              'Huge Text Transfer Package',
              'Home Terminal Transfer Protocol',
            ],
            'correctAnswer': 0,
          },
          {
            'question': 'Which is not a programming language?',
            'options': ['Python', 'JavaScript', 'MySQL', 'Java'],
            'correctAnswer': 2,
          },
          {
            'question': 'What does API stand for?',
            'options': [
              'Application Programming Interface',
              'Advanced Password Interface',
              'Application Process Input',
              'Automated Programming Interface',
            ],
            'correctAnswer': 0,
          },
        ];

  @override
  void initState() {
    super.initState();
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
            _handleTimeUp();
          }
        });
      }
    });
  }

  void _handleTimeUp() {
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        _remainingSeconds = _questionTimer;
        _selectedAnswer = null;
      });
      _startTimer();
    } else {
      _showResults();
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void selectAnswer(int index) {
    if (_selectedAnswer != null) return;
    _timer?.cancel();

    setState(() {
      _selectedAnswer = index;
      if (index == questions[currentQuestion]['correctAnswer']) {
        score++;
      }
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (currentQuestion < questions.length - 1) {
        setState(() {
          currentQuestion++;
          _remainingSeconds = _questionTimer;
          _selectedAnswer = null;
        });
        _startTimer();
      } else {
        _showResults();
      }
    });
  }

  void _showResults() {
    int quizScore = score * 10;
    User.instance.quizzesTaken++;
    User.instance.totalScore += quizScore;
    User.instance.save(); // persist to SharedPreferences

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '${widget.level} Quiz Complete! 🎉',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF00D9FF), const Color(0xFFFF006E)],
                ),
              ),
              child: Center(
                child: Text(
                  '$score/${questions.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '+ $quizScore points!',
              style: const TextStyle(
                color: Color(0xFF00D9FF),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getResultMessage(),
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate back to dashboard to see updated stats
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              );
            },
            child: const Text('Back to Dashboard'),
          ),
        ],
      ),
    );
  }

  String _getResultMessage() {
    double percentage = score / questions.length;
    if (percentage >= 1.0) return 'Perfect! You\'re an IT genius! 🌟';
    if (percentage >= 0.66) return 'Great job! Keep learning! 💪';
    if (percentage >= 0.33) return 'Good effort! Practice more! 📚';
    return 'Keep trying! You\'ll get better! 🔄';
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level} Quiz'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
            tooltip: _isPaused ? 'Resume' : 'Pause',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${currentQuestion + 1}/${questions.length}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _remainingSeconds <= 10
                          ? Colors.red.withValues(alpha: 0.2)
                          : const Color(0xFF00D9FF).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer,
                          size: 18,
                          color: _remainingSeconds <= 10
                              ? Colors.red
                              : const Color(0xFF00D9FF),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _remainingSeconds.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: _remainingSeconds <= 10
                                ? Colors.red
                                : const Color(0xFF00D9FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: (currentQuestion + 1) / questions.length,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF00D9FF),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Score: $score',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF00D9FF),
                    ),
                  ),
                  if (_isPaused)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PAUSED',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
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
                  child: Text(
                    question['question'],
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: ListView.builder(
                  itemCount: question['options'].length,
                  itemBuilder: (context, index) {
                    bool isSelected = _selectedAnswer == index;
                    bool isCorrect = index == question['correctAnswer'];
                    bool showResult = _selectedAnswer != null;
                    Color? cardColor;
                    if (showResult) {
                      if (isCorrect) {
                        cardColor = Colors.green.withValues(alpha: 0.3);
                      } else if (isSelected && !isCorrect) {
                        cardColor = Colors.red.withValues(alpha: 0.3);
                      }
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: cardColor ?? const Color(0xFF1A1F3A),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _selectedAnswer == null
                                ? () => selectAnswer(index)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: showResult && isCorrect
                                            ? [Colors.green, Colors.green]
                                            : (showResult &&
                                                      isSelected &&
                                                      !isCorrect
                                                  ? [Colors.red, Colors.red]
                                                  : [
                                                      const Color(0xFF00D9FF),
                                                      const Color(0xFFFF006E),
                                                    ]),
                                      ),
                                    ),
                                    child: Center(
                                      child: showResult
                                          ? Icon(
                                              isCorrect
                                                  ? Icons.check
                                                  : (isSelected
                                                        ? Icons.close
                                                        : null),
                                              color: Colors.white,
                                              size: 20,
                                            )
                                          : Text(
                                              String.fromCharCode(65 + index),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      question['options'][index],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
