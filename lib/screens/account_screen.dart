import 'package:flutter/material.dart';
import '../Models/user.dart';
import 'edit_profile_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = User.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Account'), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---- Profile Header ------------------------------------------
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF00D9FF),
                            const Color(0xFFFF006E),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey),
                    ),
                    if (user.inGameName.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF00D9FF).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '@${user.inGameName}',
                          style: const TextStyle(
                            color: Color(0xFF00D9FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ---- Edit / Delete buttons -----------------------------------
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const EditProfileScreen()),
                      ),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showDeleteConfirmation(context),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ---- Account Details -----------------------------------------
              Text('Account Details',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              _buildDetailCard(context,
                  icon: Icons.fitness_center,
                  title: 'Current Level',
                  value: _getCurrentLevel(user)),
              const SizedBox(height: 12),
              _buildDetailCard(context,
                  icon: Icons.monitor_weight,
                  title: 'Weight',
                  value:
                      user.weight != null ? '${user.weight} kg' : 'Not set'),
              const SizedBox(height: 12),
              _buildDetailCard(context,
                  icon: Icons.height,
                  title: 'Height',
                  value:
                      user.height != null ? '${user.height} cm' : 'Not set'),
              const SizedBox(height: 32),

              // ---- Workout Experience Stats --------------------------------
              Text('Workout Experience',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.totalXp}',
                          label: 'Total XP',
                          color: const Color(0xFF00D9FF))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.totalReps}',
                          label: 'Total Reps',
                          color: const Color(0xFFFF006E))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.exercisesCompleted}',
                          label: 'Workouts',
                          color: Colors.greenAccent)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildStatBox(context,
                          value: _formatSeconds(user.totalWorkoutSeconds),
                          label: 'Time Spent',
                          color: Colors.orangeAccent)),
                ],
              ),
              const SizedBox(height: 32),

              // ---- Quiz Stats ----------------------------------------------
              Text('Quiz Performance',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.quizzesTaken}',
                          label: 'IT Quizzes',
                          color: const Color(0xFFFF006E))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.workoutQuizzesPassed}',
                          label: 'Passed',
                          color: Colors.greenAccent)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildStatBox(context,
                          value: '${user.workoutQuizzesFailed}',
                          label: 'Failed',
                          color: Colors.redAccent)),
                ],
              ),
              const SizedBox(height: 12),
              _buildDetailCard(context,
                  icon: Icons.star,
                  title: 'Total Score',
                  value: '${user.totalScore} pts'),
              const SizedBox(height: 32),

              // ---- Workout History -----------------------------------------
              Text('Workout History',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              if (user.workoutHistory.isEmpty)
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: const Center(
                      child: Text('No workouts yet. Start your first session!',
                          style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                )
              else
                // Show most recent first, cap at 20
                ...user.workoutHistory.reversed
                    .take(20)
                    .map((entry) => _buildHistoryTile(context, entry)),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Helpers --------------------------------------------------------------

  String _getCurrentLevel(User user) {
    int beginner =
        user.completedStages.where((s) => s.startsWith('Beginner')).length;
    int intermediate =
        user.completedStages.where((s) => s.startsWith('Intermediate')).length;
    if (intermediate >= 20) return 'Advanced';
    if (intermediate > 0 || beginner >= 10) return 'Intermediate';
    if (beginner > 0) return 'Beginner Stage ${beginner + 1}';
    return 'Beginner';
  }

  String _formatSeconds(int totalSeconds) {
    if (totalSeconds < 60) return '${totalSeconds}s';
    if (totalSeconds < 3600) {
      final m = totalSeconds ~/ 60;
      final s = totalSeconds % 60;
      return '${m}m ${s}s';
    }
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    return '${h}h ${m}m';
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Account deletion initiated'),
                    backgroundColor: Colors.red),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context,
      {required IconData icon,
      required String title,
      required String value}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00D9FF)),
            const SizedBox(width: 16),
            Expanded(
                child: Text(title,
                    style: Theme.of(context).textTheme.bodyMedium)),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(BuildContext context,
      {required String value, required String label, required Color color}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(BuildContext context, WorkoutHistoryEntry entry) {
    final dateStr =
        '${entry.completedAt.day}/${entry.completedAt.month}/${entry.completedAt.year}';
    final timeStr =
        '${entry.completedAt.hour.toString().padLeft(2, '0')}:${entry.completedAt.minute.toString().padLeft(2, '0')}';
    final durationStr = _formatSeconds(entry.durationSeconds);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    entry.quizPassed ? Icons.check_circle : Icons.cancel,
                    color: entry.quizPassed ? Colors.greenAccent : Colors.redAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.exerciseName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _difficultyColor(entry.difficulty)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.difficulty[0].toUpperCase() +
                          entry.difficulty.substring(1),
                      style: TextStyle(
                          color: _difficultyColor(entry.difficulty),
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _miniStat(Icons.repeat, '${entry.reps} reps'),
                  _miniStat(Icons.star, '+${entry.xpEarned} XP'),
                  _miniStat(Icons.timer, durationStr),
                  _miniStat(Icons.calendar_today, '$dateStr $timeStr'),
                ],
              ),
              if (entry.quizAttempts > 0) ...[
                const SizedBox(height: 6),
                Text(
                  'Quiz: ${entry.quizPassed ? "Passed" : "Not passed"} (${entry.quizAttempts} ${entry.quizAttempts == 1 ? "retry" : "retries"})',
                  style: TextStyle(
                    color: entry.quizPassed
                        ? Colors.greenAccent
                        : Colors.orangeAccent,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white38),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.greenAccent;
      case 'intermediate':
        return Colors.orangeAccent;
      case 'advanced':
        return Colors.redAccent;
      default:
        return const Color(0xFF00D9FF);
    }
  }
}
