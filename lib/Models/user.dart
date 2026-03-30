import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Workout History Entry – one completed workout session
// ---------------------------------------------------------------------------

class WorkoutHistoryEntry {
  final String exerciseName;
  final String difficulty;
  final int reps;
  final int xpEarned;
  final int durationSeconds;
  final int quizAttempts;
  final bool quizPassed;
  final DateTime completedAt;

  const WorkoutHistoryEntry({
    required this.exerciseName,
    required this.difficulty,
    required this.reps,
    required this.xpEarned,
    required this.durationSeconds,
    required this.quizAttempts,
    required this.quizPassed,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
    'exerciseName': exerciseName,
    'difficulty': difficulty,
    'reps': reps,
    'xpEarned': xpEarned,
    'durationSeconds': durationSeconds,
    'quizAttempts': quizAttempts,
    'quizPassed': quizPassed,
    'completedAt': completedAt.toIso8601String(),
  };

  factory WorkoutHistoryEntry.fromJson(Map<String, dynamic> json) {
    return WorkoutHistoryEntry(
      exerciseName: json['exerciseName'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      reps: json['reps'] as int? ?? 0,
      xpEarned: json['xpEarned'] as int? ?? 0,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      quizAttempts: json['quizAttempts'] as int? ?? 0,
      quizPassed: json['quizPassed'] as bool? ?? false,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

// ---------------------------------------------------------------------------
// User Model
// ---------------------------------------------------------------------------

class User {
  final String id;
  final String email;
  String name;
  String inGameName;
  double? weight;
  double? height;
  int currentLevel;
  int currentStage;
  int exercisesCompleted;
  int quizzesTaken;
  int totalScore;
  bool dailyReminderEnabled;
  int reminderHour;
  int reminderMinute;
  Set<String> completedStages;

  // ---- Workout-specific stats -----------------------------------------------
  int totalXp;
  int totalReps;
  int totalWorkoutSeconds;
  int workoutQuizzesPassed;
  int workoutQuizzesFailed;
  List<WorkoutHistoryEntry> workoutHistory;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.inGameName = '',
    this.weight,
    this.height,
    this.currentLevel = 1,
    this.currentStage = 1,
    this.exercisesCompleted = 0,
    this.quizzesTaken = 0,
    this.totalScore = 0,
    this.dailyReminderEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    Set<String>? completedStages,
    this.totalXp = 0,
    this.totalReps = 0,
    this.totalWorkoutSeconds = 0,
    this.workoutQuizzesPassed = 0,
    this.workoutQuizzesFailed = 0,
    List<WorkoutHistoryEntry>? workoutHistory,
  })  : completedStages = completedStages ?? {},
        workoutHistory = workoutHistory ?? [];

  void completeStage(String level, int stage, int score) {
    String stageKey = '${level}_$stage';
    completedStages.add(stageKey);
    exercisesCompleted++;
    totalScore += score;

    // Progress to next stage
    if (stage < 10) {
      currentStage = stage + 1;
    } else if (level == 'Beginner') {
      currentLevel = 2;
      currentStage = 1;
    } else if (level == 'Intermediate') {
      currentLevel = 3;
      currentStage = 1;
    }
  }

  // ---- Serialisation --------------------------------------------------------

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'inGameName': inGameName,
    'weight': weight,
    'height': height,
    'currentLevel': currentLevel,
    'currentStage': currentStage,
    'exercisesCompleted': exercisesCompleted,
    'quizzesTaken': quizzesTaken,
    'totalScore': totalScore,
    'dailyReminderEnabled': dailyReminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'completedStages': completedStages.toList(),
    'totalXp': totalXp,
    'totalReps': totalReps,
    'totalWorkoutSeconds': totalWorkoutSeconds,
    'workoutQuizzesPassed': workoutQuizzesPassed,
    'workoutQuizzesFailed': workoutQuizzesFailed,
    'workoutHistory': workoutHistory.map((e) => e.toJson()).toList(),
  };

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '1',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? 'New User',
      inGameName: json['inGameName'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      currentLevel: json['currentLevel'] as int? ?? 1,
      currentStage: json['currentStage'] as int? ?? 1,
      exercisesCompleted: json['exercisesCompleted'] as int? ?? 0,
      quizzesTaken: json['quizzesTaken'] as int? ?? 0,
      totalScore: json['totalScore'] as int? ?? 0,
      dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? false,
      reminderHour: json['reminderHour'] as int? ?? 9,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      completedStages: (json['completedStages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          {},
      totalXp: json['totalXp'] as int? ?? 0,
      totalReps: json['totalReps'] as int? ?? 0,
      totalWorkoutSeconds: json['totalWorkoutSeconds'] as int? ?? 0,
      workoutQuizzesPassed: json['workoutQuizzesPassed'] as int? ?? 0,
      workoutQuizzesFailed: json['workoutQuizzesFailed'] as int? ?? 0,
      workoutHistory: (json['workoutHistory'] as List<dynamic>?)
              ?.map((e) => WorkoutHistoryEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // ---- Persistence ----------------------------------------------------------

  static const _storageKey = 'techfit_user_profile';

  /// Save this user's data to SharedPreferences.
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(toJson()));
  }

  /// Load user data from SharedPreferences into the singleton.
  /// Returns true if data was found and loaded.
  static Future<bool> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return false;
    try {
      final data = json.decode(raw) as Map<String, dynamic>;
      _instance = User.fromJson(data);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---- Singleton ------------------------------------------------------------

  static User? _instance;

  static User get instance {
    _instance ??= User(
      id: '1',
      email: 'user@techfit.com',
      name: 'New User',
    );
    return _instance!;
  }

  /// Replace the singleton (e.g. after login or loading from storage).
  static void setInstance(User user) {
    _instance = user;
  }

  static void reset() {
    _instance = null;
  }
}
