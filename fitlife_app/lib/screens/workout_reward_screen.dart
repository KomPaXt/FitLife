import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../widgets/app_scaffold.dart';

class WorkoutRewardScreen extends StatelessWidget {
  const WorkoutRewardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Workout Complete',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 110),
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7C3AED),
                  Color(0xFF2563EB),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.white,
                  size: 86,
                ),
                const SizedBox(height: 22),
                const Text(
                  'Workout Complete 🔥',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '+100 XP added to your FitLife rank',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          Row(
            children: [
              _RewardStat(
                title: 'Level',
                value: '${AppData.level}',
                icon: Icons.military_tech,
              ),
              const SizedBox(width: 14),
              _RewardStat(
                title: 'XP',
                value: '${AppData.xp}',
                icon: Icons.bolt,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              _RewardStat(
                title: 'Streak',
                value: '${AppData.currentStreak}d',
                icon: Icons.local_fire_department,
              ),
              const SizedBox(width: 14),
              _RewardStat(
                title: 'Workouts',
                value: '${AppData.workoutsCompleted}',
                icon: Icons.fitness_center,
              ),
            ],
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text(
                'Back to Home',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _RewardStat({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF7C3AED)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            Text(title, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}