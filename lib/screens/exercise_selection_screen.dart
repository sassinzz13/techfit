/// Exercise Selection Screen – lets the user pick a workout exercise
/// and difficulty before launching the live camera workout.
library;

import 'package:flutter/material.dart';

import '../Models/exercise.dart';
import 'workout_screen.dart';

class ExerciseSelectionScreen extends StatefulWidget {
  const ExerciseSelectionScreen({super.key});

  @override
  State<ExerciseSelectionScreen> createState() =>
      _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  DifficultyLevel _selectedDifficulty = DifficultyLevel.beginner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Exercise'), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Difficulty',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              _buildDifficultySelector(),
              const SizedBox(height: 28),
              Text(
                'Exercises',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              ...ExerciseCatalogue.all.map(_buildExerciseCard),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Difficulty Selector -------------------------------------------------

  Widget _buildDifficultySelector() {
    return Row(
      children: DifficultyLevel.values.map((d) {
        final isSelected = d == _selectedDifficulty;
        final label = d.name[0].toUpperCase() + d.name.substring(1);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              selectedColor: const Color(0xFF00D9FF),
              backgroundColor: const Color(0xFF1A1F3A),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF0A0E27) : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (_) => setState(() => _selectedDifficulty = d),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---- Exercise Card -------------------------------------------------------

  Widget _buildExerciseCard(ExerciseDefinition exercise) {
    final target =
        exercise.targets[_selectedDifficulty] ?? exercise.targets.values.first;
    final icon = _iconForExercise(exercise.id);

    String targetLabel;
    switch (exercise.inputType) {
      case ExerciseInputType.camera:
        targetLabel = '$target reps';
      case ExerciseInputType.gps:
        targetLabel = '$target m';
      case ExerciseInputType.timerWithFormCheck:
        targetLabel = '${target}s hold';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _launchWorkout(exercise),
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
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00D9FF).withValues(alpha: 0.15),
                  ),
                  child: Icon(icon, color: const Color(0xFF00D9FF), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exercise.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    Text(
                      targetLabel,
                      style: const TextStyle(
                        color: Color(0xFF00D9FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exercise.xpPerUnit} XP/unit',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white24,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchWorkout(ExerciseDefinition exercise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WorkoutScreen(exercise: exercise, difficulty: _selectedDifficulty),
      ),
    );
  }

  IconData _iconForExercise(String id) {
    switch (id) {
      case 'push_ups':
        return Icons.fitness_center;
      case 'jumping_jacks':
        return Icons.directions_run;
      case 'squats':
        return Icons.accessibility_new;
      case 'running':
        return Icons.directions_walk;
      case 'plank':
        return Icons.timer;
      default:
        return Icons.sports;
    }
  }
}
